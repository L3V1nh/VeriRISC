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



module mem_rand_test (mem_if intf);
// SYSTEMVERILOG: timeunit and timeprecision specification
timeunit 1ns;
timeprecision 1ns;

// SYSTEMVERILOG: new data types - bit ,logic
bit         debug = 1;
logic [7:0] rdata;      // stores data read from memory for checking

logic [7:0] random;
logic [7:0] memory_mirror[32];
bit ok;

// Monitor Results
  initial begin
      $timeformat ( -9, 0, " ns", 9 );
// SYSTEMVERILOG: Time Literals
      #40000ns $display ( "MEMORY TEST TIMEOUT" );
      $finish;
    end

initial
  begin: memtest
  
  int error_status;
  $monitor("[UNDER THE HOOD] Time=%0t | random_val=%c | rdata=%c", 
             $time,  random, rdata);
    $display("Random Test");
    error_status = 0;

    for (int i = 0; i< 32; i++) begin
      ok = randomize(random) with {
            random dist {
                [8'h41:8'h5a] :/ 80,
                [8'h61:8'h7a] :/ 20
            };
        };
      if(!ok) $error("Randomization Failed!");
       intf.write_mem(i, random);
       memory_mirror[i] = random;
    end
       
       
    for (int i = 0; i<32; i++)
      begin
       // Read every address location
        intf.read_mem(i, rdata);
        if(rdata !== memory_mirror[i]) begin
          error_status++;
          $display("address=%0d data=%h should be %0d", i, rdata, memory_mirror[i]);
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
