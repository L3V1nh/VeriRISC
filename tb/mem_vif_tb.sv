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
  virtual mem_if vif;
  randc ;
  rand  bit [7:0] data;
  logic [7:0] read_data;
  function new(bit [4:0] addr = 0, bit [7:0] data = 0);
    this.addr = addr;
    this.data = data;
  endfunction

  function void configure(virtual mem_if vif)
    this.vif = vif;
  endfunction

  constraint c1 {
    data dist {
        [8'h41:8'h5A] :/ 80,  
        [8'h61:8'h7a] :/ 20  
    };
  }
  task write_mem (input bit debug = 0);
    @(negedge vif.clk);
    vif.read    <= '0;
    vif.write   <= '1;
    vif.addr    <= addr;
    vif.data_in <= data;
    if(debug) $display("[WRITE] Address: %h, Data: %h", addr, data);
  endtask

  task read_mem(input bit debug = 0);
    @(negedge vif.clk);
    vif.write   <= '0;
    vif.read    <= '1;
    vif.addr    <= addr; 
    #6; 
    read_data = vif.data_out;
    if(debug) $display("[READ] Address: %h, Data: %h", addr, read_data);
  endtask
endclass //random_test



initial
  begin: memtest
  
  random_test rd;
  int error_status;
  rd = new();
  rd.configure(intf);
  $dumpfile("mem.vcd");
  $dumpvars(0, top);
    $display("Random Test");
    
    error_status = 0;

    for (int i = 0; i< 32; i++) begin
       ok = rd.randomize();
        if(!ok) $error("Randomization Failed!");
        rd.write_mem(.debug(1));
       memory_mirror[i] = rd.data;
       address_mirror[i] = rd.addr;
    end
       
   
       
    for (int i = 0; i < 32; i++) begin
      rd.addr = address_mirror[i]; 
      
      rd.read_mem(.debug(1));
      if(rd.read_data !== memory_mirror[i]) begin
        error_status++;
        $display("ERROR: address=%0d data=%h should be %h", address_mirror[i], rd.read_data, memory_mirror[i]);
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
