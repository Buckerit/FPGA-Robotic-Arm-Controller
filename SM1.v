module SM1 (
	input clock, reset, sm_clken, extender_enbl, extender,
	input [3:0] extender_pos,
	output reg extender_dir, extender_in_motion, extended, grappler_enbl
);

	// encoding section

	parameter WAIT = 3'b000; 
	parameter RELEASE = 3'b001; 
	parameter EXTENDING = 3'b010; // extending
	parameter EXTENDEDWAIT = 3'b011; 
	parameter EXTENDEDRELEASE = 3'b100;
	parameter RETRACTING = 3'b101; // retracting

	reg [2:0] current_state, next_state;

	// Register section
	always @(posedge clock) 
	
	begin
		if (reset)
			current_state <= WAIT;
		else if (sm_clken)
			current_state <= next_state;
		else
			current_state <= current_state;
	end
	

	// Transition section
	
	always @(*) 
	
	begin
	next_state = current_state;

	case (current_state)

		WAIT:
			if ((extender_enbl == 1'b1) && (extender == 1'b1))
				next_state = RELEASE;
			else
				next_state = WAIT;

		RELEASE:
			if (extender == 1'b1)
				next_state = RELEASE;
			else
				next_state = EXTENDING;

		EXTENDING:
			if (extender_pos == 4'b1111)
				next_state = EXTENDEDWAIT;
			else
				next_state = EXTENDING;

		EXTENDEDWAIT:
			if ((extender_enbl == 1'b1) && (extender == 1'b1))
				next_state = EXTENDEDRELEASE;
			else
				next_state = EXTENDEDWAIT;

		EXTENDEDRELEASE:
			if (extender == 1'b1)
				next_state = EXTENDEDRELEASE;
			else
				next_state = RETRACTING;

		RETRACTING:
			if (extender_pos == 4'b0000)
				next_state = WAIT;
			else
				next_state = RETRACTING;

		default:
			next_state = WAIT;

	endcase
end

	// Decoder section
	always @(*) begin
		extender_dir = 1'b0;
		extender_in_motion = 1'b0;
		extended = 1'b0;
		grappler_enbl = 1'b0;

		case (current_state)
			WAIT: 
			begin
				extender_dir = 1'b0;
				extender_in_motion = 1'b0;
				extended = 1'b0;
				grappler_enbl = 1'b0;
			end

			RELEASE: 
			begin
				extender_dir = 1'b1;
				extender_in_motion = 1'b0;
				extended = 1'b0;
				grappler_enbl = 1'b0;
			end

			EXTENDING: 
			begin
				extender_dir = 1'b1;   
				extender_in_motion = 1'b1;
				extended = 1'b1;          
				grappler_enbl = 1'b0;
			end

			EXTENDEDWAIT: 
			begin
				extender_dir = 1'b1;
				extender_in_motion = 1'b0;
				extended = 1'b1;
				grappler_enbl = 1'b1;   
			end

			EXTENDEDRELEASE: begin
				extender_dir = 1'b0;
				extender_in_motion = 1'b0;
				extended = 1'b1;
				grappler_enbl = 1'b1;
			end

			RETRACTING: begin
				extender_dir = 1'b0;       
				extender_in_motion = 1'b1;
				extended = 1'b1;        
				grappler_enbl = 1'b0;
			end

			default: begin
				extender_dir = 1'b0;
				extender_in_motion = 1'b0;
				extended = 1'b0;
				grappler_enbl = 1'b0;
			end
		endcase
	end

endmodule