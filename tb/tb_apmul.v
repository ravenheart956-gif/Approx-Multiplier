`timescale 1ns / 1ps

module tb_apmul();

    reg [7:0] a;
    reg [7:0] b;

    wire [15:0] Out;

    apmul uut (
        .a(a), 
        .b(b), 
        .Out(Out)
    );

    initial begin
        a = 8'h00;
        b = 8'h00;

        #100;
        
        #20 a = 8'h03; b = 8'h05;
        
        #20 a = 8'h0F; b = 8'h0F; // 15 * 15
        
        #20 a = 8'h7F; b = 8'h02; // 127 * 2
        
        #20 a = 8'hFF; b = 8'hFF; // 255 * 255
        
        repeat (15) begin
            #20;
            a = $random;
            b = $random;
        end

        #50;
        $finish;
    end

    initial begin
        $monitor("Time = %0t ns | a = %3d (0x%h), b = %3d (0x%h) | Out = %5d (0x%h)", 
                 $time, a, a, b, b, Out, Out);
    end

endmodule
