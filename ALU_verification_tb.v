`include "ALU.v"

module tb_ALU;
    parameter width = 8;
    reg [3:0] opcode;
    reg [width-1:0]a,b;
    reg carry_in;
    wire [width-1:0]y;
    wire carry_out;
    wire borrow;
    wire parity;
    wire zero;
    wire invalid_op;

    //listing the opcodes
    localparam op_add = 1;        // a+b
    localparam op_add_carry = 2;  // a+b+carry_in
    localparam op_sub = 3;        //b-a
    localparam op_inc = 4;        //a+1
    localparam op_dec = 5;        //a-1
    localparam op_and = 6;        //bitwise and
    localparam op_not = 7;        //bitwise not
    localparam op_rol = 8;        //Rotate left
    localparam op_ror = 9;        //Rotate right

    integer success_count = 0,error_count = 0,test_count = 0,i = 0;

    ALU
    #(.N(width))
    ALU0
    (
        .a(a),
        .b(b),
        .carry_in(carry_in),
        .opcode(opcode),
        .y(y),
        .carry_out(carry_out),
        .borrow(borrow),
        .zero(zero),
        .parity(parity),
        .invalid_op(invalid_op)
    );

    function [width+4:0] model_ALU (input [3:0]opcode,
                                    input [width-1:0]a,
                                    input [width-1:0]b,
                                    input carry_in);
        reg [width-1:0] y;
        reg carry_out;
        reg borrow;
        reg zero;
        reg parity;
        reg invalid_op;

        begin
            y = 0;carry_out = 0; borrow = 0; invalid_op = 0;
            case(opcode)
            op_add : begin {carry_out,y} = a + b; end
            op_add_carry : begin {carry_out,y} = a + b + carry_in; end
            op_sub : begin {borrow,y} = b - a; end
            op_inc : begin {carry_out,y} = a + 1'b1; end
            op_dec : begin {borrow,y} = a - 1'b1; end
            op_and : begin y = a & b; end
            op_not : begin y = ~a; end
            op_rol : begin y = {a[width-2:0],a[width-1]}; end
            op_ror : begin y = {a[0],a[width-1:1]}; end
            default : begin invalid_op = 1; carry_out = 0; borrow = 0; end
        endcase

        parity = ^y;
        zero = (y == 0);
        model_ALU = {invalid_op,parity,zero,borrow,carry_out,y};
        end      
 endfunction

 task compare_data(input [width+4:0] expected_ALU,input [width+4:0] observed_ALU);
    begin
        if(expected_ALU === observed_ALU) begin
            $display($time," SUCCESS \t Expected invalid_op = %d | parity = %b | zero = %b | borrow = %b | carry_out = %b | y = %b",
            expected_ALU[width+4],expected_ALU[width+3],expected_ALU[width+2],expected_ALU[width+1],expected_ALU[width],expected_ALU[width-1:0]);
            $display($time," SUCCESS \t observed invalid_op = %d | parity = %b | zero = %b | borrow = %b | carry_out = %b | y = %b",
            observed_ALU[width+4],observed_ALU[width+3],observed_ALU[width+2],observed_ALU[width+1],observed_ALU[width],observed_ALU[width-1:0]);
            success_count = success_count + 1;
        end else begin
            $display($time," ERROR \t Expected invalid_op = %d | parity = %b | zero = %b | borrow = %b | carry_out = %b | y = %b",
            expected_ALU[width+4],expected_ALU[width+3],expected_ALU[width+2],expected_ALU[width+1],expected_ALU[width],expected_ALU[width-1:0]);
            $display($time," ERROR \t observed invalid_op = %d | parity = %b | zero = %b | borrow = %b | carry_out = %b | y = %b",
            observed_ALU[width+4],observed_ALU[width+3],observed_ALU[width+2],observed_ALU[width+1],observed_ALU[width],observed_ALU[width-1:0]);
            error_count = error_count +1;
        end
        test_count = test_count + 1;
    end
 endtask

wire [width+4:0]exp;

assign exp = model_ALU(opcode,a,b,carry_in);

 initial begin
    
    for(i=0;i<50;i=i+1) begin
        opcode = $random % 10'd11;
        a = $random;
        b = $random;
        carry_in = $random;

        #1;//wait for propagation delay
        $display($time," TEST %0d  | opcode = %d | a = %d | b = %d | carry_in = %b",i,opcode,a,b,carry_in);
        
        compare_data(exp,{invalid_op,parity,zero,borrow,carry_out,y});

        #2;
 end

 $display($time," TEST REPORTS success_count = %d | error_count = %d | test_count = %d",success_count,error_count,test_count);
 #40;
 $finish;
 end

endmodule