module ps2 (
    input logic clk, reset,
    input logic ps2_clk, ps2_data,
    output logic [7:0] code,
    output logic valid
);
  
  logic done, fall, data;
  logic sync1, syncNew, syncOld; 
  logic datasync1, datasync2;
  logic [3:0] counter;
  logic [10:0] store;

  assign fall = ~syncNew & syncOld;
  assign data = datasync2;

  always_ff @(posedge clk) begin
    sync1 <= ps2_clk;
    syncNew <= sync1;
    syncOld <= syncNew;
    datasync1 <= ps2_data;
    datasync2 <= datasync1;
  end
  
  always_ff @(posedge clk) begin
    if (reset) begin
      counter <= 4'b0;
      done <= 1'b0;
      valid <= 1'b0;
      code <= 8'b0;
      store <= 11'b0;
    end
    else begin
      valid <= 1'b0;                      // default: low unless we just finished

      if (fall) begin                     // one PS/2 bit arrived
        store <= {data, store[10:1]};
        if (counter == 4'd10) begin       // that was the 11th bit
          counter <= 4'd0;
          done <= 1'b1;
        end
        else
          counter <= counter + 1'b1;
      end
      
      if (done) begin                     // next clock: store now has all 11 bits
        code <= store[8:1];
        valid <= 1'b1;
        done <= 1'b0;
      end
    end
  end

endmodule
