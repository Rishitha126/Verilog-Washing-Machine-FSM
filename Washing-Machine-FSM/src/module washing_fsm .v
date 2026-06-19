module washing_fsm (
input clk,
input rst_n,
input start,
input door_closed,input filled,
input detergent_added,
input cycle_time_out,
input drained,
input spin_time_out,
output reg fill_valve_on,
output reg drain_valve_on,
 output reg door_lock,
 output reg motor_on,
 output reg add_detergent,
 output reg soap_wash,
 output reg water_wash,
 output reg done
);
localparam [2:0]
 CHECK_DOOR = 3'd0,
 FILL_WATER = 3'd1,
 ADD_DETERGENT = 3'd2,
 CYCLE = 3'd3,
 DRAIN = 3'd4,
 SPIN = 3'd5;
reg [2:0] state, next_state;
always @(posedge clk or negedge rst_n) begin // State register
 if (!rst_n)
 state <= CHECK_DOOR;
 else
 state <= next_state;
end
always @(*) begin // Next-state logic
next_state = state;
 case (state)
 HECK_DOOR:
 if (start && door_closed)
 next_state = FILL_WATER;
FILL_WATER:
 if (filled)
 next_state = ADD_DETERGENT;
ADD_DETERGENT:
 if (detergent_added)
 next_state = CYCLE;
CYCLE:
 if (cycle_time_out)
 next_state = DRAIN;
 DRAIN:
 if (drained)
 next_state = SPIN;
 SPIN:
 if (spin_time_out)
 next_state = CHECK_DOOR;
 default:
 next_state = CHECK_DOOR;
 endcase
end
always @(posedge clk or negedge rst_n) begin
 if (!rst_n) begin
 fill_valve_on <= 0;drain_valve_on <= 0; door_lock <= 0;
 motor_on <= 0;add_detergent <= 0; soap_wash <= 0;
 water_wash <= 0;done <= 0;
 end else begin
 fill_valve_on <= 0;drain_valve_on <= 0;
 door_lock <= 0;
 motor_on <= 0;
 add_detergent <= 0;
 soap_wash <= 0;
 water_wash <= 0; done <= 0;
FILL_WATER: begin
 door_lock <= 1;
 fill_valve_on <= (filled == 0); // fill until filled=1
 water_wash <= 1; // indicate water wash mode
 end
 ADD_DETERGENT: begin
 door_lock <= 1;add_detergent <= 1;
 soap_wash <= 1; // indicates soap cycle
 end
 CYCLE: begin
 door_lock <= 1;motor_on <= 1; // washing drum rotates
 end
 DRAIN: begin
 door_lock <= 1; drain_valve_on <= (drained == 0); // open valve only while not drained
 end
 SPIN: begin
 door_lock <= 1;motor_on <= 1; // spin motor
 end
 endcaseSPIN: begin
 door_lock <= 1;
 motor_on <= 1; // spin motor
 end
 endcase
if (state == SPIN && spin_time_out)
 done <= 1;
 end
end
endmodule
