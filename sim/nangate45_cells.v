`timescale 1ns/1ps
module CLKBUF_X1 (
    input A,
    output Z
);
    assign Z=A;
endmodule
module CLKBUF_X3(
    input A,
    output Z
);
  assign Z=A;  
endmodule
module INV_X1 (
    input A,
    output ZN
);
    assign ZN=~A;
endmodule
module INV_X2 (
    input A,
    output ZN
);
    assign ZN=~A;
endmodule
module DFF_X1 (
    input D,
    input CK,
    output reg Q,
    output QN
);
    always @(posedge CK) begin
        Q<=D;
    end
    assign QN=~Q;
endmodule
module AND2_X1 (
    input A1,A2,
    output ZN
);
    assign ZN=A1&A2;
endmodule
module AND3_X1 (
    input A1,A2,A3,
    output ZN
);
    assign ZN=A1&A2&A3;
endmodule
module AND4_X1 (
    input A1,A2,A3,A4,
    output ZN
);
    assign ZN=A1&A2&A3&A4;
endmodule
module OR2_X1 (
    input A1,A2,
    output ZN
);
    assign ZN=A1|A2;
endmodule
module OR3_X1 (
    input A1,A2,A3,
    output ZN
);
    assign ZN=A1|A2|A3;
endmodule
module OR4_X1 (
    input A1,A2,A3,A4,
    output ZN
);
    assign ZN=A1|A2|A3|A4;
endmodule
module NAND2_X1 (
    input A1,A2,
    output ZN
);
    assign ZN=~(A1&A2);
endmodule
module NAND3_X1 (
    input A1,A2,A3,
    output ZN
);
    assign ZN=~(A1&A2&A3);
endmodule
module NAND4_X1 (
    input A1,A2,A3,A4,
    output ZN
);
    assign ZN=~(A1&A2&A3&A4);
endmodule
module XOR2_X1 (
    input A,B,
    output Z
);
    assign Z=A^B;
endmodule
module XNOR2_X1 (
    input A,B,
    output ZN
);
    assign ZN=~(A^B);
endmodule
module NOR2_X1 (
    input A1,A2,
    output ZN
);
    assign ZN=~(A1|A2);
endmodule
module NOR3_X1 (
    input A1,A2,A3,
    output ZN
);
    assign ZN=~(A1|A2|A3);
endmodule
module NOR4_X1 (
    input A1,A2,A3,A4,
    output ZN
);
    assign ZN=~(A1|A2|A3|A4);
endmodule
module AOI21_X1 (
    input A, B1, B2,
    output ZN
);
    assign ZN = ~(A | (B1 & B2));
endmodule
module AOI22_X1 (
    input A1, A2, B1, B2,
    output ZN
);
    assign ZN = ~((A1 & A2) | (B1 & B2));
endmodule
module AOI211_X1 (
    input A, B, C1, C2,
    output ZN
);
    assign ZN = ~(A | B | (C1 & C2));
endmodule
module AOI221_X1 (
    input A, B1, B2, C1, C2,
    output ZN
);
    assign ZN = ~(A | (B1 & B2) | (C1 & C2));
endmodule
module OAI21_X1 (
    input A, B1, B2,
    output ZN
);
    assign ZN = ~(A & (B1 | B2));
endmodule
module OAI211_X1 (
    input A, B, C1, C2,
    output ZN
);
    assign ZN = ~(A & B & (C1 | C2));
endmodule
module OAI221_X1 (
    input A, B1, B2, C1, C2,
    output ZN
);
    assign ZN = ~(A & (B1 | B2) & (C1 | C2));
endmodule
module OAI33_X1 (
    input A1, A2, A3, B1, B2, B3,
    output ZN
);
    assign ZN = ~((A1 | A2 | A3) & (B1 | B2 | B3));
endmodule
module TAPCELL_X1 (); endmodule
module FILLCELL_X1 (); endmodule
module FILLCELL_X2 (); endmodule
module FILLCELL_X4 (); endmodule
module FILLCELL_X8 (); endmodule
module FILLCELL_X16 (); endmodule
module FILLCELL_X32 (); endmodule

