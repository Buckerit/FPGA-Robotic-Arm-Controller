module SM2 (
	input clock, reset, sm_clken, grappler_enbl, grappler,
	output reg grappler_on

	);
	
	 // State encoding

	
	parameter OFFWAIT = 2'b00;
	parameter OFFRELEASE = 2'b01;
	parameter ONWAIT = 2'b10;
	parameter ONRELEASE = 2'b11;
	
	reg[1:0] current_state, next_state;
	
	// Register section
    // Sequential logic only
	 
	always @(posedge clock)
	
		begin
			if (reset)
				current_state <= OFFWAIT;
			else if (sm_clken)
				current_state <= next_state;
			else
				current_state <= current_state;
		end
		
	
    // Transition section
    // Combinational logic only

    always @(*) 
	 begin
	 
    next_state = current_state;

	 case (current_state)
		OFFWAIT:
			if (grappler_enbl)
				if (grappler)
					next_state = OFFRELEASE;
				else
					next_state = OFFWAIT;
			else
				next_state = OFFWAIT;

		OFFRELEASE:
			if (grappler)
				next_state = OFFRELEASE;
			else
				next_state = ONWAIT;

		ONWAIT:
			if (grappler_enbl)
				if (grappler)
					next_state = ONRELEASE;
				else
					next_state = ONWAIT;
			else
				next_state = ONWAIT;

		ONRELEASE:
			if (grappler)
				next_state = ONRELEASE;
			else
				next_state = OFFWAIT;

		default:
			next_state = OFFWAIT;
	endcase
	end
	
	// Decoder Section
	always @(*) 
	
	begin
		grappler_on = 1'b0;

		case (current_state)
			OFFWAIT: 
				begin
				grappler_on = 1'b0;
				end
			OFFRELEASE: 
				begin
				grappler_on = 1'b0;
				end
			ONWAIT: 
				begin
				grappler_on = 1'b1;
				end
			ONRELEASE: 
				begin
				grappler_on = 1'b1;
				end
			default: 
				begin
				grappler_on = 1'b0;
				end
		endcase
	end

endmodule