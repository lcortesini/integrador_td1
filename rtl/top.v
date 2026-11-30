
module top(
	input reset,
	input clk,			  //Reloj de  mi máquina de estados
	input p0,p1,p2,p3,     //Botonees de cada  piso
	input fc0,fc1,fc2,fc3,  //Finales de carrera de cada piso
	output reg[1:0] M,   //Motor [subir,bajar] (1-->Prendido, 0--->Apagado)
	 
	output wire [6:0] seg,  //display 
	output wire [3:0] an    //Display que se prendera en el baysys!!
	 );

		fsm fsm1 (
	    reset,
	    clk,			  //Reloj de  mi máquina de estados
	    p0,p1,p2,p3,     //Botonees de cada  piso
	    fc0,fc1,fc2,fc3,  //Finales de carrera de cada piso
	    M,   //Motor [subir,bajar] (1-->Prendido, 0--->Apagado)
	    seg,  //display 
	    an    //Display que se prendera en el baysys!!
    );

endmodule
