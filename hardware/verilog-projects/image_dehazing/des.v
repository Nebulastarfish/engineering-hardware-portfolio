module line_buffer_3x3 #(parameter WIDTH = 640) (
    input clk, rst_n,
    input [7:0] r_in, g_in, b_in,
    // Output 3x3 Window
    output reg [7:0] r11, r12, r13, r21, r22, r23, r31, r32, r33,
    output reg [7:0] g11, g12, g13, g21, g22, g23, g31, g32, g33,
    output reg [7:0] b11, b12, b13, b21, b22, b23, b31, b32, b33
);

    // Two separate memory blocks for two lines
    // Combined 24-bit (8R, 8G, 8B)
    (* ram_style = "block" *) reg [23:0] mem_line1 [0:WIDTH-1];
    (* ram_style = "block" *) reg [23:0] mem_line2 [0:WIDTH-1];

    reg [23:0] line1_q, line2_q;
    reg [$clog2(WIDTH)-1:0] addr;

    // --- 1. Address Counter ---
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) addr <= 0;
        else addr <= (addr == WIDTH-1) ? 0 : addr + 1;
    end

    // --- 2. Synchronous BRAM Read/Write ---
    always @(posedge clk) begin
        // Line 1: Stores the incoming pixel
        line1_q <= mem_line1[addr];
        mem_line1[addr] <= {r_in, g_in, b_in};

        // Line 2: Stores what was previously in Line 1
        line2_q <= mem_line2[addr];
        mem_line2[addr] <= line1_q;
    end

    // --- 3. 3x3 Sliding Window (Shift Registers) ---
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {r11,r12,r13,r21,r22,r23,r31,r32,r33} <= 0;
            {g11,g12,g13,g21,g22,g23,g31,g32,g33} <= 0;
            {b11,b12,b13,b21,b22,b23,b31,b32,b33} <= 0;
        end else begin
            // Row 3: Current incoming line
            r33 <= r_in; r32 <= r33; r31 <= r32;
            g33 <= g_in; g32 <= g33; g31 <= g32;
            b33 <= b_in; b32 <= b33; b31 <= b32;

            // Row 2: Delayed by 1 line (Output of mem_line1)
            r23 <= line1_q[23:16]; r22 <= r23; r21 <= r22;
            g23 <= line1_q[15:8];  g22 <= g23; g21 <= g22;
            b23 <= line1_q[7:0];   b22 <= b23; b21 <= b22;

            // Row 1: Delayed by 2 lines (Output of mem_line2)
            r13 <= line2_q[23:16]; r12 <= r13; r11 <= r12;
            g13 <= line2_q[15:8];  g12 <= g13; g11 <= g12;
            b13 <= line2_q[7:0];   b12 <= b13; b11 <= b12;
        end
    end
endmodule
module dark_bright_channel_unit (
    input [7:0] r11, r12, r13, r21, r22, r23, r31, r32, r33,
    input [7:0] g11, g12, g13, g21, g22, g23, g31, g32, g33,
    input [7:0] b11, b12, b13, b21, b22, b23, b31, b32, b33,
    output [7:0] dark_ch,
    output [7:0] bright_ch
);
    // Combinational Functions
    function [7:0] min3(input [7:0] a, b, c); 
        min3 = (a < b) ? ((a < c) ? a : c) : ((b < c) ? b : c); 
    endfunction
    
    function [7:0] max3(input [7:0] a, b, c); 
        max3 = (a > b) ? ((a > c) ? a : c) : ((b > c) ? b : c); 
    endfunction

    // Stage 1: Per-pixel Min/Max
    wire [7:0] p_min [1:9];
    wire [7:0] p_max [1:9];

    assign p_min[1] = min3(r11, g11, b11); assign p_max[1] = max3(r11, g11, b11);
    assign p_min[2] = min3(r12, g12, b12); assign p_max[2] = max3(r12, g12, b12);
    assign p_min[3] = min3(r13, g13, b13); assign p_max[3] = max3(r13, g13, b13);
    assign p_min[4] = min3(r21, g21, b21); assign p_max[4] = max3(r21, g21, b21);
    assign p_min[5] = min3(r22, g22, b22); assign p_max[5] = max3(r22, g22, b22);
    assign p_min[6] = min3(r23, g23, b23); assign p_max[6] = max3(r23, g23, b23);
    assign p_min[7] = min3(r31, g31, b31); assign p_max[7] = max3(r31, g31, b31);
    assign p_min[8] = min3(r32, g32, b32); assign p_max[8] = max3(r32, g32, b32);
    assign p_min[9] = min3(r33, g33, b33); assign p_max[9] = max3(r33, g33, b33);

    // Stage 2: 9-input Comparator Tree (Combinational)
    wire [7:0] m1_n = min3(p_min[1], p_min[2], p_min[3]);
    wire [7:0] m2_n = min3(p_min[4], p_min[5], p_min[6]);
    wire [7:0] m3_n = min3(p_min[7], p_min[8], p_min[9]);

    wire [7:0] m1_x = max3(p_max[1], p_max[2], p_max[3]);
    wire [7:0] m2_x = max3(p_max[4], p_max[5], p_max[6]);
    wire [7:0] m3_x = max3(p_max[7], p_max[8], p_max[9]);

    assign dark_ch   = min3(m1_n, m2_n, m3_n);
    assign bright_ch = max3(m1_x, m2_x, m3_x);

endmodule

// ALE: Compressed to 2 Cycles
module atmospheric_light_estimation_5cyc (
    input clk, rst_n,
    input [7:0] dark_channel_3x3, r_orig, g_orig, b_orig,
    output reg [7:0] air_r, air_g, air_b
);
    reg [9:0] intensity_reg;
    reg [9:0] max_intensity;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {air_r, air_g, air_b} <= {8'd180, 8'd180, 8'd180};
            max_intensity <= 10'd0;
            intensity_reg <= 10'd0;
        end else begin
            // Stage 1: Calculate Intensity
            intensity_reg <= r_orig + g_orig + b_orig;
            
            // Stage 2: Compare and Lock (using r_orig/dark_ch directly to save a cycle)
           if (dark_channel_3x3 > 8'd200 && intensity_reg > max_intensity
    && r_orig > 8'd160 && g_orig > 8'd160 && b_orig > 8'd160) begin
                max_intensity <= intensity_reg;
                air_r <= r_orig; air_g <= g_orig; air_b <= b_orig;
            end
        end
    end
endmodule

// TME: Compressed to 2 Cycles
module transmission_map_estimation_5cyc (
    input clk, rst_n,
    input [7:0] dark_channel_3x3,
    output reg [7:0] t_out
);
    reg [15:0] stage1_mul;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            stage1_mul <= 0; t_out <= 8'd255;
        end else begin
            // Stage 1: Multiply
            stage1_mul <= dark_channel_3x3 * 8'd229;
            // Stage 2: Subtract and Clamp (Combined)
            if ((8'd255 - stage1_mul[15:8]) < 8'd20) t_out <= 8'd20;
            else t_out <= 8'd255 - stage1_mul[15:8];
        end
    end
endmodule

module scene_recovery_5cyc (
    input clk, rst_n,
    input [7:0] p_in, air, t_in,
    output reg [7:0] p_out
);
    // LUT: stores (255 / t) * 256 for Q8.8 fixed point
    reg [15:0] inv_t_lut [0:255];
    integer k;
    initial begin
        for (k = 0; k < 256; k = k + 1)
            inv_t_lut[k] = (k < 76) ? 16'd862 : (16'd65025 / k); // Using 0.3 floor for stability
    end

    // Pipeline Registers
    reg signed [17:0] diff_q;
    reg signed [33:0] product_q;
    reg [7:0] air_d1, air_d2;

    // Intermediate result wire (replaces the 'automatic' variable)
    wire signed [17:0] result_w = (product_q >>> 8) + $signed({10'd0, air_d2});

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            diff_q <= 0;
            product_q <= 0;
            air_d1 <= 0;
            air_d2 <= 0;
            p_out <= 0;
        end else begin
            // Cycle 1: Subtraction
            diff_q <= $signed({10'd0, p_in}) - $signed({10'd0, air});
            air_d1 <= air;

            // Cycle 2: Fixed-point Multiply
            product_q <= diff_q * $signed({18'd0, inv_t_lut[t_in]});
            air_d2 <= air_d1;

            // Cycle 3: Saturation and Clipping
            if (result_w > 18'sd255)      p_out <= 8'd255;
            else if (result_w < 18'sd0)   p_out <= 8'd0;
            else                          p_out <= result_w[7:0];
        end
    end
endmodule

module dehazing_system_top_final (
    input clk, rst_n,
    input [7:0] r_in, g_in, b_in,
    output [7:0] r_out, g_out, b_out
);
    wire [7:0] wr11, wr12, wr13, wr21, wr22, wr23, wr31, wr32, wr33;
    wire [7:0] wg11, wg12, wg13, wg21, wg22, wg23, wg31, wg32, wg33;
    wire [7:0] wb11, wb12, wb13, wb21, wb22, wb23, wb31, wb32, wb33;

    wire [7:0] dark_ch, bright_ch;   // FIX #2: bright_ch must be declared
    wire [7:0] t_map, air_r, air_g, air_b;

    // 1. Line Buffer - FIX #1: module name was 'line_buffer_3x3_bram', 
    //    must match the actual defined module 'line_buffer_3x3'
    line_buffer_3x3 #(.WIDTH(1920)) buffer_inst (
        .clk(clk), .rst_n(rst_n),
        .r_in(r_in), .g_in(g_in), .b_in(b_in),
        .r11(wr11), .r12(wr12), .r13(wr13),
        .r21(wr21), .r22(wr22), .r23(wr23),
        .r31(wr31), .r32(wr32), .r33(wr33),
        .g11(wg11), .g12(wg12), .g13(wg13),
        .g21(wg21), .g22(wg22), .g23(wg23),
        .g31(wg31), .g32(wg32), .g33(wg33),
        .b11(wb11), .b12(wb12), .b13(wb13),
        .b21(wb21), .b22(wb22), .b23(wb23),
        .b31(wb31), .b32(wb32), .b33(wb33)
    );

    // 2. Dark/Bright Channel - combinational (0 cycles)
    dark_bright_channel_unit dcbc_inst (
        .r11(wr11), .r12(wr12), .r13(wr13),
        .r21(wr21), .r22(wr22), .r23(wr23),
        .r31(wr31), .r32(wr32), .r33(wr33),
        .g11(wg11), .g12(wg12), .g13(wg13),
        .g21(wg21), .g22(wg22), .g23(wg23),
        .g31(wg31), .g32(wg32), .g33(wg33),
        .b11(wb11), .b12(wb12), .b13(wb13),
        .b21(wb21), .b22(wb22), .b23(wb23),
        .b31(wb31), .b32(wb32), .b33(wb33),
        .dark_ch(dark_ch),
        .bright_ch(bright_ch)   // FIX #2: now properly connected
    );

    // 3. ALE & TME - 2 cycles each
    atmospheric_light_estimation_5cyc ale_inst (
        .clk(clk), .rst_n(rst_n),
        .dark_channel_3x3(dark_ch),
        .r_orig(wr22), .g_orig(wg22), .b_orig(wb22),
        .air_r(air_r), .air_g(air_g), .air_b(air_b)
    );

    transmission_map_estimation_5cyc tme_inst (
        .clk(clk), .rst_n(rst_n),
        .dark_channel_3x3(dark_ch),
        .t_out(t_map)
    );

    // 4. Delay Line: align wr22 pixel with t_map (2 cycles)
    reg [7:0] r_p_del [0:1], g_p_del [0:1], b_p_del [0:1];
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            r_p_del[0] <= 0; r_p_del[1] <= 0;
            g_p_del[0] <= 0; g_p_del[1] <= 0;
            b_p_del[0] <= 0; b_p_del[1] <= 0;
        end else begin
            r_p_del[0] <= wr22; r_p_del[1] <= r_p_del[0];
            g_p_del[0] <= wg22; g_p_del[1] <= g_p_del[0];
            b_p_del[0] <= wb22; b_p_del[1] <= b_p_del[0];
        end
    end

    // 5. Scene Recovery - 3 cycles
    scene_recovery_5cyc srm_r (.clk(clk), .rst_n(rst_n), .p_in(r_p_del[1]), .air(air_r), .t_in(t_map), .p_out(r_out));
    scene_recovery_5cyc srm_g (.clk(clk), .rst_n(rst_n), .p_in(g_p_del[1]), .air(air_g), .t_in(t_map), .p_out(g_out));
    scene_recovery_5cyc srm_b (.clk(clk), .rst_n(rst_n), .p_in(b_p_del[1]), .air(air_b), .t_in(t_map), .p_out(b_out));

endmodule