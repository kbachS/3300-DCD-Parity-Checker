`timescale 1ns / 1ps

module Parallel_to_Serial_Parity(clock, reset, command, B, Sout, Oddparity, done);
input clock, reset, command;
input [7:0] B;
output reg Sout;
output reg Oddparity;
output reg done;
localparam n = 8;
localparam [1:0] s1= 2'b00, s2=2'b01, s3=2'b10;
reg [3:0] bit_count, i;
reg [n-1:0] B_reg;
reg [1:0] state_reg, state_next;
reg [26:0] counter;
reg outsignal;
    //Slow clock
    always @(posedge clock)
        begin
            counter = counter + 1;
            if (counter == 100_000_000)
            begin
                outsignal=~outsignal;
                counter =0;
            end
        end
            

    // Parity check
    always @(posedge outsignal, negedge reset) begin
        if (!reset) begin 
            state_reg <= s1;
            bit_count <= 4'b0000;
            done <= 1'b0;
            Oddparity <= 1'b0;
        end else begin 
            state_reg <= state_next;
            case(state_reg)
                s1: begin
                    if (command) begin
                        state_next <= s2;
                        Sout <= 1'b0;
                        B_reg <= B;
                        i <= 0;
                        bit_count <= 0;
                    end else begin
                        state_next <= s1;
                    end
                end
                
                s2: begin
                    if (i == 4'b0111) begin
                        state_next = s3;
                    end
                    if (B_reg[0] == 1'b1) begin
                        bit_count = bit_count + 1;
                        Sout = 1'b1;
                    end else begin
                        Sout = 1'b0;
                    end
                    B_reg = B_reg >> 1;
                    i = i + 1;
                end
                
                s3: begin
                    done = 1'b1;
                    if (bit_count % 2 == 0) begin
                        Oddparity = 1'b1;
                    end 
                end
                
                default: state_next <= s1;
            endcase
        end
    end
endmodule