`timescale 1ns/1ps

module washing_fsm_tb;

reg clk;
reg rst_n;
reg start;
reg door_closed;
reg filled;
reg detergent_added;
reg cycle_time_out;
reg drained;
reg spin_time_out;

wire fill_valve_on;
wire drain_valve_on;
wire door_lock;
wire motor_on;
wire add_detergent;
wire soap_wash;
wire water_wash;
wire done;

// DUT Instantiation
washing_fsm DUT (
.clk(clk),
.rst_n(rst_n),
.start(start),
.door_closed(door_closed),
.filled(filled),
.detergent_added(detergent_added),
.cycle_time_out(cycle_time_out),
.drained(drained),
.spin_time_out(spin_time_out),
.fill_valve_on(fill_valve_on),
.drain_valve_on(drain_valve_on),
.door_lock(door_lock),
.motor_on(motor_on),
.add_detergent(add_detergent),
.soap_wash(soap_wash),
.water_wash(water_wash),
.done(done)
);

// Clock Generation
always #5 clk = ~clk;

initial begin
clk = 0;

rst_n = 0;
start = 0;
door_closed = 0;
filled = 0;
detergent_added = 0;
cycle_time_out = 0;
drained = 0;
spin_time_out = 0;

// Reset
#20;
rst_n = 1;

// CHECK_DOOR -> FILL_WATER
#10;
start = 1;
door_closed = 1;

// FILL_WATER -> ADD_DETERGENT
#20;
filled = 1;

// ADD_DETERGENT -> CYCLE
#20;
detergent_added = 1;

// CYCLE -> DRAIN
#20;
cycle_time_out = 1;

// DRAIN -> SPIN
#20;
drained = 1;

// SPIN -> DONE
#20;
spin_time_out = 1;

#20;
$finish;

end

initial begin
$monitor("Time=%0t start=%b filled=%b detergent=%b drain=%b spin=%b done=%b",
$time,start,filled,detergent_added,drained,spin_time_out,done);
end

endmodule

