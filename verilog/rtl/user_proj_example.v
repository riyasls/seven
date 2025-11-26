`default_nettype none

module user_proj_example #(
    parameter BITS = 7
)(
`ifdef USE_POWER_PINS
    inout vccd1,
    inout vssd1,
`endif
    input  wb_clk_i,
    input  wb_rst_i,

    input  [BITS-1:0] io_in,
    output [BITS-1:0] io_out,
    output [BITS-1:0] io_oeb
);

    // Only lower 7 bits drive the 7-segment LEDs
    wire [6:0] led_out;

    // Instantiate 7-segment module
    seven_segment_seconds inst (
        .clk(wb_clk_i),
        .reset(wb_rst_i),
        .update_compare(1'b0),
        .compare_in(24'h100),
        .led_out(led_out)
    );

    //-----------------------------------------
    // DRIVE UPPER BITS TO 0 FOR WAVEFORM
  assign io_out = { {(BITS-7){1'b0}}, led_out };  
  assign io_oeb = { {(BITS-7){1'b0}}, 7'b0 };     

endmodule

`default_nettype wire

