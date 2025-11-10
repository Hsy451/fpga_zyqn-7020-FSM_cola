`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/10/25 19:01:21
// Design Name: 
// Module Name: tb_Simple_FSM
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tb_Simple_FSM( );
reg [0:0]   clk;
reg         rst_n;
reg         Pi_ture;
wire        out_cola;
wire        out_cola_time;
initial begin
clk=1'b1;
rst_n<=1'b0;
#20
rst_n<=1'b1;
end
always #10 clk=~clk;
reg rst_meta,rst_sync;
always@(posedge clk or negedge rst_n)begin
if(!rst_n)begin
        rst_meta <= 1'b0;
        rst_sync <= 1'b0;
end
else begin
rst_meta<=1'b1;
rst_sync<=rst_meta;
end
end
wire rst_sybc_n=rst_sync;
always@(posedge clk or negedge rst_sybc_n)
begin 
if(!rst_sybc_n)
Pi_ture<=1'b0;
else
Pi_ture<={$random}%2;
end
////将 RTL 模块中的内部信号引入到 Testbench 模块中进行观察
//------------------------------------------------------------
wire [2:0] state = u_FSM.state;

initial begin
    $timeformat(-9,0,"ns",6);
    $monitor("@time %t: pi_money=%b,state=%b,po_cola=%b",$time,Pi_ture,state,out_cola);
end 




FSM 
#(.IDEL(3'b001),
.ONE(3'b010),
.TWO(3'b100),
.Time_3s(28'd15_000_000)
)
u_FSM
(
.clk(clk),
.rst_n(rst_n),
.Pi_ture(Pi_ture),
.Po_cola(out_cola),
.Po_cola_time(out_cola_time)      // 呼吸灯状态指示
    );

endmodule
