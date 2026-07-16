///////////////////////////////////////////////////////////////////////////
// (c) Copyright 2013 Cadence Design Systems, Inc. All Rights Reserved.
//
// File name   : mem_intf_tb.sv
// Title       : Memory Testbench Module
// Project     : SystemVerilog Training
// Created     : 2013-4-8
// Description : Defines the Memory testbench module
// Notes       :
// 
///////////////////////////////////////////////////////////////////////////



module mem_randclass_test (mem_if intf);
// SYSTEMVERILOG: timeunit and timeprecision specification
timeunit 1ns;
timeprecision 1ns;

// SYSTEMVERILOG: new data types - bit ,logic
logic [7:0] rdata;      // stores data read from memory for checking

logic [7:0] memory_mirror[32];
logic [4:0] address_mirror[32];
bit ok;

// Monitor Results
  initial begin
      $timeformat ( -9, 0, " ns", 9 );
// SYSTEMVERILOG: Time Literals
      #40000ns $display ( "MEMORY TEST TIMEOUT" );
      $finish;
    end



class random_test;
  // randc guarantees each address is generated once before repeating.
  randc bit [4:0] addr;
  rand  bit [7:0] data;
  function new(bit [4:0] init_addr, bit [7:0] init_data);
        this.addr = init_addr;
        this.data = init_data;
  endfunction

  constraint c1 {
    data dist {
        [8'h41:8'h5A] :/ 80,  
        [8'h61:8'h7a] :/ 20  
    };

  virtual interface mem_if vif;
  
  task  write_mem (input logic [4:0] address, input logic [7:0] data, input bit debug = 0);
    @ (negedge clk);
    read <= '0;
    write <= '1;
    addr <= address;
    data_in <= data;
    if(debug) $display("Address: %h, Write Data:%h", address, data);
  endtask

  task  read_mem(input logic [4:0] address, output logic [7:0] read_data, input bit debug = 0);
    @ (negedge clk);
    write <= '0;
    read <= '1;
    addr <= address;
    #6 read_data = data_out;
    if(debug) $display("Address: %h, Read Data:%h", address, read_data);
  endtask
}
endclass //random_test



initial
  begin: memtest
  random_test rd;
  int error_status;
  rd = new(5'h00, 8'h00);
 
  $monitor("[UNDER THE HOOD] Time=%0t | rdata=%c", $time, rdata);
    $display("Random Test");
    
    error_status = 0;

    for (int i = 0; i< 32; i++) begin
       ok = rd.randomize();
        if(!ok) $error("Randomization Failed!");
        intf.write_mem(rd.addr, rd.data);
       memory_mirror[i] = rd.data;
       address_mirror[i] = rd.addr;
    end
       
   
       
    for (int i = 0; i<32; i++)
      begin
       // Read every address location
        intf.read_mem(address_mirror[i], rdata);
        if(rdata !== memory_mirror[i]) begin
          error_status++;
          $display("address=%0d data=%h should be %h", address_mirror[i], rdata, memory_mirror[i]);
        end
      end

   // print results of test
    printstatus(error_status);

    $finish;
  end

// add read_mem and write_mem tasks
// add result print function
  function void printstatus(input int status);
    if (status == 0)
      $display("TEST PASSED");
    else
      $display("TEST FAILED: %0d error(s)", status);
  endfunction

endmodule
