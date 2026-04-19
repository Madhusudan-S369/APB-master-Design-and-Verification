`timescale 1ns / 1ps

//This top module code (RTL) acts as the master for the protocol whereas the testbench acts as the slave.
module apb_master(clk, reset_n, transfer, addr, wdata, write, pselx, penable, paddr, pwdata, pwrite, pready);
    input clk;
    input reset_n;// Asynchronous reset // active low
    input transfer;
	 
    // data provided in TB
	 input [31:0] addr; 
    input [31:0] wdata;
    input write;
	 
    output reg pselx;
    output reg penable;
    output reg [31:0] paddr;
    output reg [31:0] pwdata;
    output reg pwrite;
    output reg pready;
	 
	 // 3 different states represented as per state diagram
	 parameter idle = 2'b00; 
	 parameter setup = 2'b01;
	 parameter access = 2'b11;
	 
	 reg [1:0] current_state, next_state;
	 //input logic
	 always@(posedge clk or negedge reset_n)
	 begin
		if(~reset_n)
			current_state <= idle; // when reset, start from a known state i.e., IDLE 
		else
			current_state <= next_state; // when clk, move to next state ( as seen in ff)
	end
	
	always@(current_state or transfer or pready)// If new tool just use always@(*)
	begin
		case (current_state)
			idle : next_state = transfer? setup : idle;
			setup : next_state = access;
			access :begin
			if (~pready)
				next_state = access;
			else
				next_state = transfer? setup : idle;
			end
			default : next_state = idle; // To avoid not needed looping and for definitivity
		endcase
	end
	
	//Output logic
	always@(posedge clk or negedge reset_n)
	begin
		if(~reset_n)
			begin
				pselx <= 0;
				penable <= 0;
				paddr <= 0;
				pwdata <= 0;
				pwrite <= 0;
			end
		else
			begin
				case(next_state)
					idle : begin
						pselx <= 1'b0;
						penable <= 1'b0;
					end
					
					setup : begin
						pselx <= 1'b1;
						penable <= 1'b0; // Address phase
						
						// Provided as input in testbench
						paddr <= addr; 
						pwdata <= wdata;
						pwrite <= write;
					end
					
					access : begin
						pselx <= 1'b1;
						penable <= 1'b1; // Data phase
					end
					default : begin
						pselx <= 1'b0;
						penable <= 1'b0;
					end
				endcase
			end
	end
endmodule
