`timescale 1ns / 1ps
module fsm(
	input reset,
	input clk,			  //Reloj de  mi máquina de estados
	input p0,p1,p2,p3,     //Botonees de cada  piso
	input fc0,fc1,fc2,fc3,  //Finales de carrera de cada piso
	input pta,
	input emerg,
	output wire[1:0] M,   //Motor [subir,bajar] (1-->Prendido, 0--->Apagado)
	 
	output wire [6:0] seg,  //display 
	output wire [3:0] an,   //Display que se prendera en el baysys!!
	output wire buzzer,
	output wire led_emerg,
	output wire led_mov,
	output wire led_stop
	 );
//
	reg [25:0] contador = 0;
	reg [1:0] piso_display = 2'b00;
	reg parpadeo;
//Estado de mi motor	 
	parameter UP = 2'b10; // SUBIR(UP)
	parameter DW = 2'b01; // BAJAR(DOWN)
	parameter STP= 2'b00; // DETENIDO (STOP)
//Número de piso
   parameter PISO0 = 4'b0000;
   parameter PISO1 = 4'b0001;
   parameter PISO2 = 4'b0010;
	parameter PISO3 = 4'b0011;
//Estados que indican movimiento SUBIR Y BAJAR  
   parameter SUBIR1 = 4'b0100;
   parameter SUBIR2 = 4'b0101;
	parameter SUBIR3 = 4'b0110;
	
   parameter BAJAR0 = 4'b0111;
	parameter BAJAR1 = 4'b1000;
	parameter BAJAR2 = 4'b1001;
   
//Estado Actual
   reg [3:0] state = PISO0;
   reg [1:0] M_fsm = STP;

//Lógica de Bloqueo combinacional
   wire bloqueo = pta | emerg;
   assign M = bloqueo ? STP : M_fsm;
   assign buzzer    = emerg;
   assign led_emerg = emerg;
   assign led_mov   = (M != STP);
   assign led_stop  = ((state == PISO0) || (state == PISO1) || (state == PISO2) || (state == PISO3)) && (M == STP) && !emerg; // Ver esta condicion

//Divisor de frecuencias
always @(posedge clk) begin
	if(reset) 
		contador<= 0;
	else
		contador <= contador + 1;
	end

//INSTANCIA DE CONTROLADR DE DISPLAY
		Display D1 (
			.clk(contador[23]),
			.piso(piso_display),
			.parpadeo(parpadeo),
			.seg(seg),
			.an(an)
		);
//RESTO
   always@(posedge clk)
      if (reset) begin
         state <= PISO0;
         M_fsm <= STP;
			piso_display <= 2'b00;
			parpadeo <= 1'b0;
      end
      else
			case (state)
            PISO0 : begin
               if (!bloqueo) begin
               if (p0)
                  state <= PISO0;
               else if (p1)
                  state <= SUBIR1;
					else if (p2)
                  state <= SUBIR2;
					else if (p3)
                  state <= SUBIR3;
					else						//SI NO SE PULSA NADA "MANTEGO EL PISO 0".
                  state <= PISO0;
               end
               M_fsm <= STP;
					piso_display <= 2'b00;
					parpadeo <= 1'b0;
            end
            PISO1 : begin
               if (!bloqueo) begin
               if (p0)
                  state <= BAJAR0;
               else if (p1)
                  state <= PISO1;
					else if (p2)
                  state <= SUBIR2;
					else if (p3)
                  state <= SUBIR3;
					else						//SI NO SE PULSA NADA "MANTEGO EL PISO 1".
                  state <= PISO1;
               end
               M_fsm <= STP;
					piso_display <= 2'b01;
					parpadeo <= 1'b0;
            end
				PISO2 : begin
               if (!bloqueo) begin
               if (p0)
                  state <= BAJAR0;
               else if (p1)
                  state <= BAJAR1;
					else if (p2)
                  state <= PISO2;
					else if (p3)
                  state <= SUBIR3;
					else						//SI NO SE PULSA NADA "MANTEGO EL PISO 2".
                  state <= PISO2;
               end
               M_fsm <= STP;
					piso_display <= 2'b10;
					parpadeo <= 1'b0;
            end
				PISO3 : begin
               if (!bloqueo) begin
               if (p0)
                  state <= BAJAR0;
               else if (p1)
                  state <= BAJAR1;
					else if (p2)
                  state <= BAJAR2;
					else if (p3)
                  state <= PISO3;
					else						//SI NO SE PULSA NADA "MANTEGO EL PISO 3".
                  state <= PISO3;
               end
               M_fsm <= STP;
					piso_display <= 2'b11;
					parpadeo <= 1'b0;
            end
				
				
				//Estados de movimiento
				SUBIR1 : begin
               if (fc1)
                  state <= PISO1;
               else
                  state <= SUBIR1;
               M_fsm <= UP;
					piso_display <= 2'b01; //(NO ES EL PISO ACTUAL ES EL PISO AL Q ESTAS MOVIENDOTE)
					parpadeo <= 1'b1;
            end
				SUBIR2 : begin
               if (fc2)
                  state <= PISO2;
               else
                  state <= SUBIR2;
               M_fsm <= UP;
					piso_display <= 2'b10;
					parpadeo <= 1'b1;
            end
            SUBIR3 : begin
               if (fc3)
                  state <= PISO3;
               else
                  state <= SUBIR3;
               M_fsm <= UP;
					piso_display <= 2'b11;
					parpadeo <= 1'b1;
            end
            BAJAR0 : begin
               if (fc0)
                  state <= PISO0;
               else
                  state <= BAJAR0;
               M_fsm <= DW;
					piso_display <= 2'b00;
					parpadeo <= 1'b1;
            end
				BAJAR1 : begin
               if (fc1)
                  state <= PISO1;
               else
                  state <= BAJAR1;
               M_fsm <= DW;
					piso_display <= 2'b01;
					parpadeo <= 1'b1;
            end
				BAJAR2 : begin
               if (fc2)
                  state <= PISO2;
               else
                  state <= BAJAR2;
               M_fsm <= DW;
					piso_display <= 2'b10;
					parpadeo <= 1'b1;
            end
				default: begin
					state<=PISO1;
					M_fsm<=STP;
					piso_display <= 2'b00;
					parpadeo <= 1'b0;
					
				end
         endcase
endmodule
