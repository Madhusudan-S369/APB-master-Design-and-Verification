`timescale 1ns / 1ps

module apb_slave_TB_v;

	// Inputs
	reg clk;
	reg reset_n;
	reg transfer;
	reg [31:0] addr;
	reg [31:0] wdata;
	reg write;

	// Outputs
	wire pselx;
	wire penable;
	wire [31:0] paddr;
	wire [31:0] pwdata;
	wire pwrite;
	
	reg pready; // slave controls the Pready

	// Instantiate the Unit Under Test (UUT)
	apb_master uut (
		.clk(clk), 
		.reset_n(reset_n), 
		.transfer(transfer), 
		.addr(addr), 
		.wdata(wdata), 
		.write(write), 
		.pselx(pselx), 
		.penable(penable), 
		.paddr(paddr), 
		.pwdata(pwdata), 
		.pwrite(pwrite), 
		.pready(pready)
	);

	always #5 clk = ~clk; // clock generation
	
	initial begin
		// Initialize Inputs
		clk = 0;
		transfer = 0;
		reset_n = 0;
		addr = 0;
		wdata = 0;
		write = 0;
		pready = 0;
		
		#20;
		reset_n = 1;//reset release, However, nothing seen till a clock pulse.

		//------Write operation (Master -> Slave)------//
			@ (posedge clk);
			//---------SETUP PHASE--------//
			transfer = 1;
			addr = 32'habcd_1234; // slave address
			wdata = 32'hface_aace; // data to slave
			write = 1;
			
			@(posedge clk);
			transfer = 0; // Signal removed after SETUP PHASE as it's only a single cycle 
			// Transfer used only to start a transaction, not to move forward
			
			repeat(2)
			@(posedge clk);
			
			pready = 1;// transaction is completed
			
			@(posedge clk);
			pready = 0;// Cleared for next transaction
			
			//--------Read operation (Master <- Slave)---------//
			
			@(posedge clk);
			addr = 32'habcd_1234;
			write = 0;
			transfer = 1;
			
			@(posedge clk);
			transfer = 0;
			
			repeat(2)
			@(posedge clk);
			
			pready = 1;// transaction is completed
			
			@(posedge clk);
			pready = 0;// Cleared for next transaction
			
			//----Back 2 Back WRITE------//
			@ (posedge clk);
			transfer = 1;
			addr = 32'h1111_2222; // slave address
			wdata = 32'haaaa_bbbb; // data to slave
			write = 1;
			
			@(posedge clk);
			transfer = 0; 
			
			repeat(2)
			@(posedge clk);
			
			pready = 1;// transaction is completed
			
			@(posedge clk);
			pready = 0;// Cleared for next transaction
			write = 1;
			addr = 32'h3333_4444;
			wdata = 32'hcccc_dddd;
			transfer = 1;
			
			@(posedge clk);
			transfer = 0;
			pready = 1;// immediate complete
			
			@(posedge clk);
			pready = 0;// Cleared for next transaction
			
			#50;
			$finish;
		end  
endmodule

