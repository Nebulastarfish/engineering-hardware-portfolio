//==============================================================================
// Module: heartbeat_detector
// Description: Detects heartbeat by comparing signal with threshold
// Author: [Nihar raj]
// Date: [8-1-2026]
//==============================================================================

module heartbeat_detector (
    input wire clk,                      // System clock (100 MHz)
    input wire rst,                      // Asynchronous active-high reset
    input wire [7:0] heartbeat_signal,   // 8-bit heartbeat input (0-255)
    output reg beat_detected             // Output: 1 when beat detected
);

    //==========================================================================
    // Parameter Declaration
    //==========================================================================
    parameter THRESHOLD = 8'd128;        // Detection threshold (mid-scale)
    
    //==========================================================================
    // Internal Signal Declaration
    //==========================================================================
    wire comparison_result;              // Comparator output
    
    //==========================================================================
    // Comparator Logic (Combinational)
    //==========================================================================
    // Generates high when heartbeat_signal exceeds threshold
    assign comparison_result = (heartbeat_signal > THRESHOLD);
    
    //==========================================================================
    // Output Register (Sequential)
    //==========================================================================
    // Synchronizes detection to clock edge
    // Asynchronous reset clears output
    always @(posedge clk or posedge rst) begin
        if (rst)
            beat_detected <= 1'b0;       // Reset: Clear output
        else
            beat_detected <= comparison_result;  // Update on clock edge
    end
    
    //==========================================================================
    // Alternative Implementation (Direct comparison in always block)
    //==========================================================================
    /*
    always @(posedge clk or posedge rst) begin
        if (rst)
            beat_detected <= 0;
        else if (heartbeat_signal > THRESHOLD)
            beat_detected <= 1;
        else
            beat_detected <= 0;
    end
    */

endmodule

//==============================================================================
// Design Notes:
// 1. Uses magnitude comparator for signal comparison
// 2. D flip-flop synchronizes output to system clock
// 3. Asynchronous reset ensures immediate clearing
// 4. Parameter allows easy threshold adjustment
// 5. Suitable for FPGA implementation
//==============================================================================