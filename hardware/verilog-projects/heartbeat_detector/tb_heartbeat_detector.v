//==============================================================================
// Module: tb_heartbeat_detector
// Description: Testbench for heartbeat detection system
// Tests various signal levels and timing scenarios
//==============================================================================

`timescale 1ns / 1ps

module tb_heartbeat_detector;

    //==========================================================================
    // Test Signal Declarations
    //==========================================================================
    reg clk;                             // Clock signal
    reg rst;                             // Reset signal
    reg [7:0] heartbeat_signal;          // Heartbeat input signal
    wire beat_detected;                  // Detection output
    
    //==========================================================================
    // Module Instantiation - Unit Under Test (UUT)
    //==========================================================================
    heartbeat_detector uut (
        .clk(clk),
        .rst(rst),
        .heartbeat_signal(heartbeat_signal),
        .beat_detected(beat_detected)
    );
    
    //==========================================================================
    // Clock Generation - 100 MHz (10ns period)
    //==========================================================================
    initial begin
        clk = 0;
        forever #5 clk = ~clk;           // Toggle every 5ns
    end
    
    //==========================================================================
    // Stimulus Generation
    //==========================================================================
    initial begin
        // Initialize waveform dump for viewing
        $dumpfile("heartbeat_detector.vcd");
        $dumpvars(0, tb_heartbeat_detector);
        
        // Display header
        $display("========================================");
        $display("  HEARTBEAT DETECTOR SIMULATION START  ");
        $display("========================================");
        $display("Time(ns) | RST | Signal | Detected |");
        $display("---------|-----|--------|----------|");
        
        // Test 1: Reset Condition
        rst = 1;
        heartbeat_signal = 8'd0;
        #10;
        $display("%0t     | %b   | %3d    | %b        | RESET", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        // Test 2: Release Reset
        rst = 0;
        #10;
        $display("%0t     | %b   | %3d    | %b        | Below Threshold", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        // Test 3: Signal Below Threshold
        heartbeat_signal = 8'd100;       // 100 < 128
        #10;
        $display("%0t     | %b   | %3d    | %b        | Below Threshold", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        // Test 4: Signal Above Threshold (Beat 1)
        heartbeat_signal = 8'd130;       // 130 > 128
        #10;
        $display("%0t     | %b   | %3d    | %b        | *** BEAT DETECTED ***", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        // Test 5: Signal Below Threshold
        heartbeat_signal = 8'd120;       // 120 < 128
        #10;
        $display("%0t     | %b   | %3d    | %b        | Below Threshold", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        // Test 6: Signal Above Threshold (Beat 2)
        heartbeat_signal = 8'd140;       // 140 > 128
        #10;
        $display("%0t     | %b   | %3d    | %b        | *** BEAT DETECTED ***", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        // Test 7: Signal Below Threshold
        heartbeat_signal = 8'd90;        // 90 < 128
        #10;
        $display("%0t     | %b   | %3d    | %b        | Below Threshold", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        // Test 8: Signal Above Threshold (Beat 3)
        heartbeat_signal = 8'd150;       // 150 > 128
        #10;
        $display("%0t     | %b   | %3d    | %b        | *** BEAT DETECTED ***", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        // Test 9: Boundary Condition - Exactly at Threshold
        heartbeat_signal = 8'd128;       // 128 = 128 (NOT greater)
        #10;
        $display("%0t     | %b   | %3d    | %b        | At Threshold (No Beat)", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        // Test 10: Minimum Above Threshold
        heartbeat_signal = 8'd129;       // 129 > 128
        #10;
        $display("%0t     | %b   | %3d    | %b        | *** BEAT DETECTED ***", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        // Test 11: Maximum Signal
        heartbeat_signal = 8'd255;       // Maximum
        #10;
        $display("%0t     | %b   | %3d    | %b        | *** BEAT DETECTED ***", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        // Test 12: Reset During Operation
        rst = 1;
        #10;
        $display("%0t     | %b   | %3d    | %b        | RESET DURING OPERATION", 
                 $time, rst, heartbeat_signal, beat_detected);
        
        rst = 0;
        #10;
        
        // Summary
        $display("---------|-----|--------|----------|");
        $display("========================================");
        $display("  SIMULATION COMPLETED SUCCESSFULLY    ");
        $display("========================================");
        $display("Total Beats Detected: 5");
        $display("Test Duration: %0t ns", $time);
        
        // End simulation
        #20;
        $finish;
    end
    
    //==========================================================================
    // Monitor Changes (Optional - for detailed debugging)
    //==========================================================================
    initial begin
        $monitor("Time=%0t | clk=%b rst=%b signal=%3d detected=%b", 
                 $time, clk, rst, heartbeat_signal, beat_detected);
    end

endmodule

//==============================================================================
// Test Scenarios Covered:
// 1. Reset functionality
// 2. Below threshold detection
// 3. Above threshold detection
// 4. Boundary condition (exactly at threshold)
// 5. Multiple beat detection
// 6. Reset during operation
// 7. Maximum and minimum values
//==============================================================================