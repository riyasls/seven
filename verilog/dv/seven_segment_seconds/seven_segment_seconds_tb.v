`default_nettype none
`timescale 1 ns / 1 ps

module seven_segment_seconds_tb;

    reg clock;
    reg RSTB;
    reg CSB;
    reg power1, power2, power3, power4;

    wire gpio;
    wire [6:0] mprj_io;
    wire [6:0] seg = mprj_io[6:0];  // lower 7 bits
    reg        io_ready;

    //----------------------------------------
    // Clock
    //----------------------------------------
    always #12.5 clock <= ~clock;

    initial clock = 0;
    
    `ifdef ENABLE_SDF
		initial begin
			$sdf_annotate("../../../sdf/user_proj_example.sdf", uut.mprj) ;
			$sdf_annotate("../../../sdf/user_project_wrapper.sdf", uut.mprj.mprj) ;
			...
			$sdf_annotate("../../../caravel/sdf/gpio_defaults_block.sdf", uut.gpio_defaults_block_37) ;
		end
	`endif 

    //----------------------------------------
    // Dump VCD
    //----------------------------------------
    initial begin
        $dumpfile("seven_segment_seconds.vcd");
        $dumpvars(0, seven_segment_seconds_tb);
    end

    //----------------------------------------
    // Power-up sequence
    //----------------------------------------
    initial begin
        power1 = 0; power2 = 0; power3 = 0; power4 = 0;
        #100 power1 = 1;
        #100 power2 = 1;
        #100 power3 = 1;
        #100 power4 = 1;
        #250000 io_ready = 1;
    end

    //----------------------------------------
    // Reset and CS
    //----------------------------------------
    initial begin
        RSTB = 0; 
        CSB = 1;
        io_ready = 0;
        #500 RSTB = 1;
        #500 CSB = 0;
    end

    //----------------------------------------
    // Monitor mprj_io
    //----------------------------------------
    always @(mprj_io) begin
      if(io_ready) begin
        #1 $display("MPRJ_IO = %010h | LED = %02h",
                     (mprj_io & 7'h0000007F),   // lower 7 bits
                     (mprj_io[6:0]));
       end
    end

    //----------------------------------------
    // Test sequence
    //----------------------------------------
    initial begin
        wait(seg == 7'b0111111); // 0
        //io_ready = 1'b1;
        wait(seg == 7'b0000110); // 1
        wait(seg == 7'b1011011); // 2
        wait(seg == 7'b1001111); // 3
        wait(seg == 7'b1100110); // 4
        wait(seg == 7'b1101101); // 5
        wait(seg == 7'b1111100); // 6
        wait(seg == 7'b0000111); // 7
        wait(seg == 7'b1111111); // 8
        wait(seg == 7'b1100111); // 9
        $finish;
    end

    //----------------------------------------
    // Instantiate Caravel
    //----------------------------------------
    wire VDD3V3 = power1;
    wire VDD1V8 = power2;
    wire VSS    = 0;

    caravel uut (
        .vddio(VDD3V3),
        .vddio_2(VDD3V3),
        .vssio(VSS),
        .vssio_2(VSS),
        .vdda(VDD3V3),
        .vssa(VSS),
        .vccd(VDD1V8),
        .vssd(VSS),
        .vdda1(VDD3V3),
        .vdda1_2(VDD3V3),
        .vdda2(VDD3V3),
        .vssa1(VSS),
        .vssa1_2(VSS),
        .vssa2(VSS),
        .vccd1(VDD1V8),
        .vccd2(VDD1V8),
        .vssd1(VSS),
        .vssd2(VSS),
        .clock(clock),
        .gpio(gpio),
        .mprj_io(mprj_io),
        .resetb(RSTB)
    );

    //----------------------------------------
    // SPI flash
    //----------------------------------------
    spiflash #(
        .FILENAME("seven_segment_seconds.hex")
    ) spiflash_inst (
        .csb(uut.flash_csb),
        .clk(uut.flash_clk),
        .io0(uut.flash_io0),
        .io1(uut.flash_io1)
    );

endmodule

`default_nettype wire

