//Arithmetic and Logical Unit
module ALU
    //parameters declerations
    #(parameter N = 8)
    //ports section
    (
        input [N-1:0]a,
        input [N-1:0]b,
        input carry_in,
        input [3:0]opcode,
        output reg [N-1:0]y,
        output reg carry_out,
        output reg borrow,
        output reg invalid_op,
        output zero,
        output parity
    );

    //local parameters are not acessable outside the module
    //defining the list of opcodes
    localparam op_add = 1;        // a+b
    localparam op_add_carry = 2;  // a+b+carry_in
    localparam op_sub = 3;        //b-a
    localparam op_inc = 4;        //a+1
    localparam op_dec = 5;        //a-1
    localparam op_and = 6;        //bitwise and
    localparam op_not = 7;        //bitwise not
    localparam op_rol = 8;        //Rotate left
    localparam op_ror = 9;        //Rotate right

    always @(*) begin
        y = 0;carry_out = 0;borrow = 0;invalid_op = 0;
        case(opcode)
            op_add : begin y = a + b; end //intented bug
            op_add_carry : begin {carry_out,y} = a + b + carry_in; end
            op_sub : begin {borrow,y} = b - a; end
            op_inc : begin {carry_out,y} = a + 1'b1; end
            op_dec : begin {borrow,y} = a - 1'b1; end
            op_and : begin y = a & b; end
            op_not : begin y = ~a; end
            op_rol : begin y = {a[N-2:0],a[N-1]}; end
            op_ror : begin y = {a[0],a[N-1:1]}; end
            default : begin invalid_op = 1; carry_out = 0; borrow = 0; end
        endcase
    end

    assign parity = ^y ;
    assign zero = (y == 0);

endmodule