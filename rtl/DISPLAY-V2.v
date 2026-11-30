`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
module Display(
	input clk, //CLOCK 1HZ,2HZ Q VIENE TOP
	input [1:0] piso, //PISO Q QUEREMOS MOSTRAR
	input parpadeo, //Indica si queremos parpadear
	output reg [6:0] seg,
	output reg [3:0] an //para indicar cual de los display prender!!
    );
	//bloque que genera el parpadeo 
	reg blink = 0;
	always @(posedge clk)
		blink <= ~blink;

   always @(*) begin
      an = 4'b1110; //habilito AN 0
		seg=7'b1111111; 
		
		if(parpadeo && blink)
			seg = 7'b11111111; //apago el display
		
		else begin
			case (piso)
            2'b00 : seg = 7'b1000000;  // plata baja
				2'b01 : seg = 7'b1111001;   // piso 1
				2'b10 : seg = 7'b0100100;   // piso 2
				2'b11 : seg = 7'b0110000;   // piso 3
				default : seg = 7'b1111111;  // 0
			endcase
		end
	 
	 end

endmodule
