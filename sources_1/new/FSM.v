`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/10/22 16:26:21
// Design Name: 
// Module Name: FSM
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
module FSM 
#(parameter IDEL=3'b001,
parameter ONE=3'b010,
parameter TWO=3'b100,
parameter Time_3s=28'd150_000_000
)
(
input wire [0:0] clk,
input wire      rst_n,
input wire     Pi_ture,
output wire     Po_cola_time      // 呼吸灯状态指示
    );
reg    Po_cola;
reg [2:0] state; 
reg Po_cola_time_en;  
reg [27:0] cnt_of_cola_time;
reg Pi_money;
//异步复位同步释放
reg rst_meta,rst_sync;
wire put_down_Pi;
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
//将 key_filter 的输出赋值给 Pi_money
always@(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    Pi_money<=1'b0;
   else
   Pi_money<=put_down_Pi;
end
wire rst_sybc_n=rst_sync;
always@(posedge clk or negedge rst_sybc_n)
begin
    if(!rst_sybc_n)
    state<=IDEL;
    else
    begin
        case(state)
               IDEL:if(Pi_money==1'b1)
                state<=ONE;
                else
                state<=IDEL;
                 ONE:if(Pi_money==1'b1)
                state<=TWO;
                else
                state<=ONE;
                TWO:if(Pi_money==1'b1)
                state<=IDEL;
                else
                state<=TWO;
                default: state<=IDEL;
         endcase
    end   
end
//二段式状态机，最常用，也很合理，1个always里面只有一个变量

// Po_cola输出逻辑
always@(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    Po_cola<=1'b0;
    else if((state==TWO) && (Pi_money==1'b1))
    Po_cola<=1'b1;
    else if(cnt_of_cola_time==Time_3s)
    Po_cola<=1'b0;
    else if(((state==IDEL) && (Pi_money==1'b1))||((state==ONE) && (Pi_money==1'b1))) 
    Po_cola<=1'b0;
    else
    Po_cola<=Po_cola;
end
//呼吸灯计数器
always@(posedge clk or negedge rst_sybc_n)
begin
    if(!rst_sybc_n)
    cnt_of_cola_time<=28'd0;
    else if(Po_cola)begin
                    if(cnt_of_cola_time==Time_3s)
                        cnt_of_cola_time<=28'd0; 
                    else 
                        cnt_of_cola_time<=cnt_of_cola_time+1'b1;
                    end
   else 
    cnt_of_cola_time<=28'b0;
end
//呼吸灯使能信号
always@(posedge clk or negedge rst_sybc_n)
begin
    if(!rst_sybc_n)
    Po_cola_time_en<=1'b0;
    else if(cnt_of_cola_time>1'b0)
                    Po_cola_time_en<=1'b1;                         
    else
    Po_cola_time_en<=1'b0;
end
// 呼吸灯使能信号（直接使用Po_cola）另外一种方法
//assign Po_cola_time_en = Po_cola;




key_filter
#(
.CNT_MAX(20'd999_999)
)
u_key_filter
(
.sys_clk(clk),   
.sys_rst_n(rst_n),  
.key_in(Pi_ture),   
.key_flag(put_down_Pi)        
);
//实例化呼吸灯
breathe_led
#(.cnt_1us_MAX(6'd49),
.cnt_1ms_MAX(10'd999),
.cnt_1s_MAX(10'd999)
)
u_breathe_led
(
.clk(clk),
.rst_n(rst_n),
.warm_led(Po_cola_time),
.enable(Po_cola_time_en)
    ); 

endmodule