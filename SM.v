module SM (
	input clock, reset, sm_clken, motion, extended, x_gt, x_eq, x_lt, y_gt, y_eq, y_lt,
	output reg capture_enable, x_cnt_en, x_cnt_up1_dwn0, y_cnt_en, y_cnt_up1_dwn0, extender_enbl, posc_err
);

	parameter IDLE = 2'b00; // idle
	parameter RELEASE = 2'b01; // motion pressed / capture
	parameter MOVE = 2'b10; // move
	parameter ERROR = 2'b11; // error
	
	reg [1:0] current_state, next_state;
	
	// Register section
	always @(posedge clock) begin
		if (reset)
			current_state <= IDLE;
		else if (sm_clken)
			current_state <= next_state;
		else
			current_state <= current_state;
	end
	
	// Transition Section
	
	always @(*) 
	begin
		next_state = current_state;
		
		case(current_state)
		
			IDLE:
				if (motion == 1'b1)
					next_state = RELEASE;
				else
					next_state = IDLE;
					
			RELEASE:
				if (motion == 1'b1)
					next_state = RELEASE;
				else if (extended == 1'b1)
					next_state = ERROR;
				else if (x_eq == 1'b1 && y_eq == 1'b1)
					next_state = IDLE;
				else 
					next_state = MOVE;
				
			MOVE:
				if ((x_eq == 1'b1) && (y_eq == 1'b1))
					next_state = IDLE;
				else
					next_state = MOVE;
			ERROR:
				if (extended == 1'b0)
					next_state = IDLE;
				else 
					next_state = ERROR;
			default:
				next_state = IDLE;
			
		endcase
	end
	
	// Decoder section
	// Mealy so the outputs may depend on current_state and inputs
	always @(*) 
	begin
		
		capture_enable = 1'b0;
		x_cnt_en = 1'b0;
		x_cnt_up1_dwn0 = 1'b0;
		y_cnt_en = 1'b0;
		y_cnt_up1_dwn0 = 1'b0;
		extender_enbl = 1'b0;
		posc_err = 1'b0;
		
		case (current_state)
			IDLE: 
				begin
					capture_enable = 1'b0;
					x_cnt_en = 1'b0;
					x_cnt_up1_dwn0 = 1'b0;
					y_cnt_en = 1'b0;
					y_cnt_up1_dwn0 = 1'b0;
					extender_enbl = 1'b1;
					posc_err = 1'b0;
				end

			RELEASE: 
				begin
					capture_enable = 1'b1;
					x_cnt_en = 1'b0;
					x_cnt_up1_dwn0 = 1'b0;
					y_cnt_en = 1'b0;
					y_cnt_up1_dwn0 = 1'b0;
					extender_enbl = 1'b1;
					posc_err = 1'b0;
				end

			MOVE: 
				begin
					capture_enable = 1'b0;
					extender_enbl = 1'b0;
					posc_err = 1'b0;

					if (x_eq == 1'b1)
						x_cnt_en = 1'b0;
					else
						x_cnt_en = 1'b1;
						

					if (x_lt == 1'b1)
						x_cnt_up1_dwn0 = 1'b1;
					else 
						x_cnt_up1_dwn0 = 1'b0;
						

					if (y_eq == 1'b1)
						y_cnt_en = 1'b0;
					else
						y_cnt_en = 1'b1;
						

					if (y_lt == 1'b1)
						y_cnt_up1_dwn0 = 1'b1;
					else 
						y_cnt_up1_dwn0 = 1'b0;
						
				end

			ERROR: 
				begin
					capture_enable = 1'b0;
					x_cnt_en = 1'b0;
					x_cnt_up1_dwn0 = 1'b0;
					y_cnt_en = 1'b0;
					y_cnt_up1_dwn0 = 1'b0;
					extender_enbl = 1'b1;
					posc_err = 1'b1;
				end

			default: 
				begin
					capture_enable = 1'b0;
					x_cnt_en = 1'b0;
					x_cnt_up1_dwn0 = 1'b0;
					y_cnt_en = 1'b0;
					y_cnt_up1_dwn0 = 1'b0;
					extender_enbl = 1'b1;
					posc_err = 1'b0;
				end
		endcase
	end

endmodule
		
			
		
	
						
				