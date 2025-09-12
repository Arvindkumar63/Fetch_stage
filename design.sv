
`include "sram.v"
`include "dram.v"
module icache_2way_fsm_dram #(
    parameter ADDR_WIDTH = 64,
    parameter DATA_WIDTH = 64,
    parameter LINE_WORDS = 64,          // Words per cache line
    parameter INDEX_BITS = 9            // Number of index bits (sets = 2^INDEX_BITS)
)(
    input                        clk,
    input                        rst,

    // ---------------- CPU Fetch Interface ----------------
    input                        icache_req_valid,
    input      [ADDR_WIDTH-1:0]  icache_req_addr,
    output reg                   icache_req_ready,
    output reg                   icache_resp_valid,
    output reg [DATA_WIDTH-1:0]  icache_resp_data,
    output reg [ADDR_WIDTH-1:0]  icache_resp_addr,
    output reg                   icache_resp_error,
    output reg                   icache_miss,

    // ---------------- Invalidate / Flush ----------------
    input                        icache_invalidate,
    output reg                   icache_flush_done
);

    // ---------------- Derived Parameters ----------------
    localparam OFFSET_BITS = $clog2(LINE_WORDS);
    localparam NUM_SETS    = (1 << INDEX_BITS);
    localparam TAG_BITS    = ADDR_WIDTH - INDEX_BITS - OFFSET_BITS;

    // ---------------- Address split ----------------
    wire [OFFSET_BITS-1:0] offset_w = icache_req_addr[OFFSET_BITS-1:0];
    wire [INDEX_BITS-1:0]  index_w  = icache_req_addr[OFFSET_BITS + INDEX_BITS-1 : OFFSET_BITS];
    wire [TAG_BITS-1:0]    tag_w    = icache_req_addr[ADDR_WIDTH-1 : INDEX_BITS + OFFSET_BITS];

    // ---------------- Meta arrays (2 ways) ----------------
    reg [TAG_BITS-1:0] tag_mem   [0:NUM_SETS-1][0:1];
    reg               valid_mem [0:NUM_SETS-1][0:1];
    reg               lru       [0:NUM_SETS-1];       // 0 => way0 is LRU, 1 => way1 is LRU
    integer i, j;

    // ---------------- SRAM (two ways) signals ----------------
    // address width = INDEX_BITS (connects to sram addr port expected by your sram model)
    reg [INDEX_BITS-1:0] sram_a;
    // way0
    reg [DATA_WIDTH-1:0] sram0_din;
    wire [DATA_WIDTH-1:0] sram0_dout;
    reg sram0_cs, sram0_we, sram0_rd;
    // way1
    reg [DATA_WIDTH-1:0] sram1_din;
    wire [DATA_WIDTH-1:0] sram1_dout;
    reg sram1_cs, sram1_we, sram1_rd;

    // instantiate SRAMs (one per way)
    // Assumes your sram module has ports: datain, dataout, addr, cs, we, rd, clk, rst
    sram u_sram0 (
        .datain (sram0_din),
        .dataout(sram0_dout),
        .addr   (sram_a),
        .cs     (sram0_cs),
        .we     (sram0_we),
        .rd     (sram0_rd),
        .clk    (clk),
        .rst    (rst)
    );

    sram u_sram1 (
        .datain (sram1_din),
        .dataout(sram1_dout),
        .addr   (sram_a),
        .cs     (sram1_cs),
        .we     (sram1_we),
        .rd     (sram1_rd),
        .clk    (clk),
        .rst    (rst)
    );

    // ---------------- DRAM signals ----------------
    reg [11:0] dram_addr;               // matches your dram module (12-bit addr)
    reg dram_cs, dram_we, dram_rd;
    reg [63:0] dram_din;
    wire [63:0] dram_dout;

    // instantiate DRAM (assumes ports: ddatain, ddataout, daddr, dcs, dwe, drd, clk, rst)
    dram u_dram (
        .ddatain(dram_din),
        .ddataout(dram_dout),
        .daddr  (dram_addr),
        .dcs    (dram_cs),
        .dwe    (dram_we),
        .drd    (dram_rd),
        .clk    (clk),
        .rst    (rst)
    );

    // ---------------- FSM ----------------
    typedef enum logic [1:0] {IDLE = 2'b00, MISS = 2'b01, REFILL = 2'b10, RESPONSE = 2'b11} state_e;
    state_e state, next_state;

    // ---------------- Pipeline / latches ----------------
    reg [INDEX_BITS-1:0] index_q;
    reg [TAG_BITS-1:0]   tag_q;
    reg                  hit0_q, hit1_q;   // latched info about which way hit
    reg [DATA_WIDTH-1:0] resp_data_q;      // holds data from DRAM refill
    reg [1:0]            chosen_way_q;     // 0 => way0, 1 => way1 (for refill)

    // combinational hits (checked from tags/valids directly)
    wire hit0 = valid_mem[index_w][0] && (tag_mem[index_w][0] == tag_w);
    wire hit1 = valid_mem[index_w][1] && (tag_mem[index_w][1] == tag_w);
    wire hit_any = hit0 | hit1;

    // ---------------- Next-state logic ----------------
    always @(*) begin
        next_state = state;
        case (state)
            IDLE:     if (icache_req_valid) next_state = hit_any ? RESPONSE : MISS;
            MISS:begin
              @(posedge clk);
              next_state = REFILL;
            end
            REFILL:   next_state = RESPONSE;
            RESPONSE: next_state = IDLE;
          default:  next_state = IDLE;
        endcase
    end

    // ---------------- Sequential logic ----------------
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            icache_req_ready <= 1'b0;
            icache_resp_valid <= 1'b0;
            icache_resp_data <= 0;
            icache_resp_addr <= 0;
            icache_resp_error <= 0;
            icache_miss <= 0;
            icache_flush_done <= 0;

            // clear mems and control signals
            sram_a <= 0;
            sram0_cs <= 0; sram0_we <= 0; sram0_rd <= 0; sram0_din <= 0;
            sram1_cs <= 0; sram1_we <= 0; sram1_rd <= 0; sram1_din <= 0;
            dram_din <= 0; dram_addr <= 0; dram_cs <= 0; dram_we <= 0; dram_rd <= 0;
            resp_data_q <= 0; chosen_way_q <= 2'b00;

            for (i = 0; i < NUM_SETS; i = i + 1) begin
                for (j = 0; j < 2; j = j + 1) begin
                    valid_mem[i][j] <= 1'b0;
                    tag_mem[i][j]   <= {TAG_BITS{1'b0}};
                end
                lru[i] <= 1'b0;
            end
        end else begin
            state <= next_state;

            // default per-cycle signals
            icache_req_ready <= (state == IDLE);
            icache_resp_valid <= 1'b0;
            icache_miss <= 1'b0;
            icache_resp_error <= 1'b0;

            // default: deassert memory controls (assert only when needed)
            sram0_cs <= 1'b0; sram0_rd <= 1'b0; sram0_we <= 1'b0;
            sram1_cs <= 1'b0; sram1_rd <= 1'b0; sram1_we <= 1'b0;
            dram_cs  <= 1'b0; dram_rd  <= 1'b0; dram_we  <= 1'b0;

            case (state)
                IDLE: begin
                    icache_flush_done <= 1'b0;

                    if (icache_invalidate) begin
                        // invalidate all ways
                        for (i = 0; i < NUM_SETS; i = i + 1) begin
                            valid_mem[i][0] <= 1'b0;
                            valid_mem[i][1] <= 1'b0;
                        end
                        icache_flush_done <= 1'b1;
                    end else if (icache_req_valid) begin
                        // sample request fields
                        index_q <= index_w;
                        tag_q   <= tag_w;
                        // latch hit info for use in RESPONSE
                        hit0_q <= hit0;
                        hit1_q <= hit1;

                        // start parallel SRAM read so sram*_dout will be available in next cycle
                        sram_a <= index_w;
                        sram0_cs <= 1'b1; sram0_rd <= 1'b1;
                        sram1_cs <= 1'b1; sram1_rd <= 1'b1;

                        // prepare dram address (lower bits)
                        dram_addr <= icache_req_addr[11:0];
                    end
                end

                MISS: begin
                    // start DRAM read
                    icache_miss <= 1'b1;
                    dram_cs <= 1'b1;
                    dram_rd <= 1'b1;
                end

                REFILL: begin
                    // dram_dout is assumed valid this cycle (we asserted dram_rd previous cycle)
                    resp_data_q <= dram_dout[DATA_WIDTH-1:0]; // lower DATA_WIDTH bits
                    // choose victim via LRU
                    if (lru[index_q] == 1'b0) begin
                        // victim = way0
                        chosen_way_q <= 2'b00;
                        // write DRAM data into way0's SRAM
                        sram_a <= index_q;
                        sram0_cs <= 1'b1;
                        sram0_we <= 1'b1;
                        sram0_din <= dram_dout[DATA_WIDTH-1:0];
                        // update meta
                        tag_mem[index_q][0] <= tag_q;
                        valid_mem[index_q][0] <= 1'b1;
                        // update LRU (now way1 becomes LRU)
                        lru[index_q] <= 1'b1;
                    end else begin
                        // victim = way1
                        chosen_way_q <= 2'b01;
                        sram_a <= index_q;
                        sram1_cs <= 1'b1;
                        sram1_we <= 1'b1;
                        sram1_din <= dram_dout[DATA_WIDTH-1:0];
                        tag_mem[index_q][1] <= tag_q;
                        valid_mem[index_q][1] <= 1'b1;
                        lru[index_q] <= 1'b0;
                    end
                end

                RESPONSE: begin
                    // respond using SRAM outputs if hit, else use refill data
                    icache_resp_addr <= icache_req_addr;
                    if (hit0_q) begin
                        // update LRU: recently used way0 => mark way1 as LRU
                        lru[index_q] <= 1'b1;
                        icache_resp_data <= sram0_dout;
                        icache_miss <= 1'b0;
                    end else if (hit1_q) begin
                        // update LRU: recently used way1 => mark way0 as LRU
                        lru[index_q] <= 1'b0;
                        icache_resp_data <= sram1_dout;
                        icache_miss <= 1'b0;
                    end else begin
                        // refill case
                        icache_resp_data <= resp_data_q;
                        icache_miss <= 1'b0;
                    end
                    icache_resp_valid <= 1'b1;
                end

            endcase
        end
    end

endmodule
