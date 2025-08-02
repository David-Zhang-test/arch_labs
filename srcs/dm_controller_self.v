// `timescale 1ns / 1ps

`include "ctrl_encode_def.v"
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/03/10 18:38:06
// Design Name: 
// Module Name: dm_controller_self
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


module dm_controller_self(
    input mem_w, 
    input [31:0] Addr_in, 
    input [31:0]Data_write, 
    input [2:0]dm_ctrl,
    input [31:0]Data_read_from_dm,
    output [31:0]Data_read,
    output [31:0]Data_write_to_dm,
    output [3:0]wea_mem
    );
    
    reg [31:0] data_read_temp;
    reg [31:0] data_write_temp;
    reg [3:0] w_mem;
    always@(*)begin
        data_read_temp = 32'b0; 
        data_write_temp = 32'b0;
        w_mem = 4'b0000;
        if(mem_w)begin // write
            
            case(dm_ctrl)
                `dm_word: begin
                    data_write_temp = Data_write;
                    w_mem = 4'b1111;
                end
                `dm_halfword: begin
                    case(Addr_in[1:0])
                        2'b00: begin
                            data_write_temp = {16'b0, Data_write[15:0]};
                            w_mem = 4'b0011;
                        end
                        2'b10: begin
                            data_write_temp = {Data_write[15:0],16'b0};
                            w_mem = 4'b1100;
                        end

                    endcase
                end
                `dm_halfword_unsigned: begin
                    
                    case(Addr_in[1:0])
                        2'b00: begin
                            data_write_temp = {16'b0, Data_write[15:0]};
                            w_mem = 4'b0011;
                        end
                        2'b10: begin
                            data_write_temp = {Data_write[15:0],16'b0};
                            w_mem = 4'b1100;
                        end
                    endcase
                end
                `dm_byte: begin
                    case(Addr_in[1:0])
                        2'b00: begin
                            data_write_temp = {24'b0, Data_write[7:0]};
                            w_mem = 4'b0001;
                        end
                        2'b01: begin
                            data_write_temp = {16'b0, Data_write[7:0],8'b0};
                            w_mem = 4'b0010;
                        end
                        2'b10: begin
                            data_write_temp = {8'b0, Data_write[7:0],16'b0};
                            w_mem = 4'b0100;
                        end
                        2'b11: begin
                            data_write_temp = {Data_write[7:0],24'b0};
                            w_mem = 4'b1000;
                        end

                    endcase
                end
                `dm_byte_unsigned: begin
                    case(Addr_in[1:0])
                        2'b00: begin
                            data_write_temp = {24'b0, Data_write[7:0]};
                            w_mem = 4'b0001;
                        end
                        2'b01: begin
                            data_write_temp = {16'b0, Data_write[7:0],8'b0};
                            w_mem = 4'b0010;
                        end
                        2'b10: begin
                            data_write_temp = {8'b0, Data_write[7:0],16'b0};
                            w_mem = 4'b0100;
                        end
                        2'b11: begin
                            data_write_temp = {Data_write[7:0],24'b0};
                            w_mem = 4'b1000;
                        end

                    endcase
                end

            endcase

        end
        else begin // read   
                    
            case(dm_ctrl)
                `dm_word: begin
                    data_read_temp = Data_read_from_dm;
                end
                `dm_halfword: begin
                    case(Addr_in[1:0])
                        2'b00: begin
                            data_read_temp = {{16{Data_read_from_dm[15]}}, Data_read_from_dm[15:0]};
                        end
                        2'b10: begin
                            data_read_temp = {{16{Data_read_from_dm[31]}}, Data_read_from_dm[31:16]};
                        end
                    endcase
                    
                end
                `dm_halfword_unsigned: begin
                    case(Addr_in[1:0])
                        2'b00: begin
                            data_read_temp = {{16'b0}, Data_read_from_dm[15:0]};
                        end
                        2'b10: begin
                            data_read_temp = {{16'b0}, Data_read_from_dm[31:16]};
                        end
                    endcase
                end
                `dm_byte: begin
                    case(Addr_in[1:0])
                        2'b00: begin
                            data_read_temp = {{24{Data_read_from_dm[7]}}, Data_read_from_dm[7:0]};
                        end
                        2'b01: begin
                            data_read_temp = {{24{Data_read_from_dm[15]}}, Data_read_from_dm[15:8]};
                        end
                        2'b10: begin
                            data_read_temp = {{24{Data_read_from_dm[23]}}, Data_read_from_dm[23:16]};
                        end
                        2'b11: begin
                            data_read_temp = {{24{Data_read_from_dm[31]}}, Data_read_from_dm[31:24]};
                        end
                    endcase
                    
                end
                `dm_byte_unsigned: begin
                    case(Addr_in[1:0])
                        2'b00: begin
                            data_read_temp = {24'b0, Data_read_from_dm[7:0]};
                        end
                        2'b01: begin
                            data_read_temp = {24'b0, Data_read_from_dm[15:8]};
                        end
                        2'b10: begin
                            data_read_temp = {24'b0, Data_read_from_dm[23:16]};
                        end
                        2'b11: begin
                            data_read_temp = {24'b0, Data_read_from_dm[31:24]};
                        end
                    endcase
                end

            endcase
        end

    end
    assign Data_read = data_read_temp;
    assign Data_write_to_dm = data_write_temp;
    assign wea_mem = w_mem;

endmodule
