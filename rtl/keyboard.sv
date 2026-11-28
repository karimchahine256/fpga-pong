module keyboard (
    input  logic       clk, reset,
    input  logic [7:0] code,
    input  logic       valid,
    output logic       w, s, up, down
);

  logic brk, ext;   // brk: last byte was F0 (release), ext: an E0 (extended key) was seen

  always_ff @(posedge clk) begin
    if (reset) begin
      brk <= 1'b0;
      ext <= 1'b0;
      w <= 1'b0;
      s <= 1'b0;
      up <= 1'b0;
      down <= 1'b0;
    end
    else if (valid) begin
      if (code == 8'hF0)
        brk <= 1'b1;
      else if (code == 8'hE0)
        ext <= 1'b1;
      else begin
        case ({ext, code})
          9'h01D: w    <= ~brk;   // W
          9'h01B: s    <= ~brk;   // S
          9'h175: up   <= ~brk;   // up arrow (E0 75)
          9'h172: down <= ~brk;   // down arrow (E0 72)
          default: ;
        endcase
        brk <= 1'b0;
        ext <= 1'b0;
      end
    end
  end

endmodule
