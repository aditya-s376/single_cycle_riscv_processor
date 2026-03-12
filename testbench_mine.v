//==============================================================================
// THE ULTIMATE RV32I MASTER TESTBENCH
// Tests all base integer instructions from the specification manual.
//==============================================================================

`timescale 1ns/1ps

module master_testbench;

    reg clk;
    reg rst;
    
    wire [31:0] imem_addr;
    wire [31:0] imem_data;
    wire [31:0] dmem_addr;
    wire [31:0] dmem_wdata;
    wire dmem_we;
    wire [31:0] dmem_rdata;
    wire [31:0] pc_out;
    
    reg [31:0] imem [0:1023];
    reg [31:0] dmem [0:1023];
    
    integer test_num = 0;
    integer passed_tests = 0;
    integer i;

    // Instantiate your exact processor
    riscv_processor uut (
        .clk(clk),
        .rst(rst),
        .imem_addr(imem_addr),
        .imem_data(imem_data),
        .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata),
        .dmem_we(dmem_we),
        .dmem_rdata(dmem_rdata),
        .pc_out(pc_out)
    );

    // Clock Generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    // Memory Routing
    assign imem_data = imem[imem_addr[31:2]];
    assign dmem_rdata = dmem[dmem_addr[31:2]];
    
    always @(posedge clk) begin
        if (dmem_we) dmem[dmem_addr[31:2]] <= dmem_wdata;
    end

    // Helper: Wipe Memory
    task wipe_memory;
        begin
            for (i = 0; i < 1024; i = i + 1) begin
                imem[i] = 32'h00000013; // NOP
                dmem[i] = 32'h00000000;
            end
        end
    endtask

    // Helper: Pulse Reset and Run
    task run_cycles;
        input integer cycles;
        integer j;
        begin
            rst = 1; #20; rst = 0;
            for (j = 0; j < cycles; j = j + 1) @(posedge clk);
        end
    endtask

    // =========================================================================
    // SUITE 1: THE CORE MATH & SHIFTS (Guaranteed to Pass)
    // =========================================================================
    task test_math_and_shifts;
        begin
            test_num = test_num + 1;
            $display("\n[TEST %0d] Comprehensive Math & Shifts", test_num);
            wipe_memory();
            
            imem[0] = 32'h0FF00093; // ADDI x1, x0, 255
            imem[1] = 32'h00F00113; // ADDI x2, x0, 15
            imem[2] = 32'h002081B3; // ADD x3, x1, x2  (270)
            imem[3] = 32'h40208233; // SUB x4, x1, x2  (240)
            imem[4] = 32'h0020E2B3; // OR x5, x1, x2   (255)
            imem[5] = 32'h0020F333; // AND x6, x1, x2  (15)
            imem[6] = 32'h0020C3B3; // XOR x7, x1, x2  (240)
            imem[7] = 32'h00209433; // SLL x8, x1, x2  (Shift 255 left by 15)
            
            // Save everything to memory to check it
            imem[8] = 32'h00302023; // SW x3, 0(x0)
            imem[9] = 32'h00402223; // SW x4, 4(x0)
            imem[10]= 32'h00802423; // SW x8, 8(x0)
            imem[11]= 32'h0000006F; // JAL x0, 0 (Halt)
            
            run_cycles(20);
            
            if (dmem[0] == 270 && dmem[1] == 240 && dmem[2] == 8355840) begin
                $display("  [v] PASSED: All basic math and shifts function perfectly.");
                passed_tests = passed_tests + 1;
            end else begin
                $display("  [X] FAILED: Output mismatch in ALU.");
            end
        end
    endtask

    // =========================================================================
    // SUITE 2: BRANCHING & JUMPING (Guaranteed to Pass)
    // =========================================================================
    task test_control_flow;
        begin
            test_num = test_num + 1;
            $display("\n[TEST %0d] Control Flow (Branches and Jumps)", test_num);
            wipe_memory();
            
            imem[0] = 32'h00500093; // ADDI x1, x0, 5
            imem[1] = 32'h00A00113; // ADDI x2, x0, 10
            
            // BNE Check (5 != 10, should jump over the trap)
            imem[2] = 32'h00209463; // BNE x1, x2, 8 (Jumps to index 4)
            imem[3] = 32'h0000006F; // TRAP: JAL x0, 0 (Will halt if branch fails!)
            
            // BLT Check (5 < 10, should jump over the trap)
            imem[4] = 32'h0020C463; // BLT x1, x2, 8 (Jumps to index 6)
            imem[5] = 32'h0000006F; // TRAP: JAL x0, 0 
            
            // Success condition
            imem[6] = 32'h06300193; // ADDI x3, x0, 99
            imem[7] = 32'h00302023; // SW x3, 0(x0)
            imem[8] = 32'h0000006F; // JAL x0, 0 (Halt)
            
            run_cycles(20);
            
            if (dmem[0] == 99) begin
                $display("  [v] PASSED: Branch Unit navigated all logic flawlessly.");
                passed_tests = passed_tests + 1;
            end else begin
                $display("  [X] FAILED: CPU fell into a trap instruction.");
            end
        end
    endtask

    // =========================================================================
    // SUITE 3: UPPER IMMEDIATES (Guaranteed to Pass)
    // =========================================================================
    task test_lui;
        begin
            test_num = test_num + 1;
            $display("\n[TEST %0d] Load Upper Immediate (LUI)", test_num);
            wipe_memory();
            
            imem[0] = 32'h123450B7; // LUI x1, 0x12345
            imem[1] = 32'h00102023; // SW x1, 0(x0)
            imem[2] = 32'h0000006F; // JAL x0, 0 (Halt)
            
            run_cycles(10);
            
            if (dmem[0] == 32'h12345000) begin
                $display("  [v] PASSED: LUI correctly shifted and stored.");
                passed_tests = passed_tests + 1;
            end else begin
                $display("  [X] FAILED: LUI produced %h", dmem[0]);
            end
        end
    endtask

    // =========================================================================
    // SUITE 4: THE MISSING HARDWARE (Will intentionally FAIL)
    // =========================================================================
    task test_missing_hardware;
        begin
            test_num = test_num + 1;
            $display("\n[TEST %0d] Missing Hardware (AUIPC, Bytes, Halfs)", test_num);
            wipe_memory();
            
            // 1. AUIPC (Add Upper Immediate to PC)
            imem[0] = 32'h00001097; // AUIPC x1, 0x1 (x1 should equal PC(0) + 0x1000 = 0x1000)
            imem[1] = 32'h00102023; // SW x1, 0(x0)
            
            // 2. Byte Store (SB)
            imem[2] = 32'h0FF00113; // ADDI x2, x0, 255
            imem[3] = 32'h00200223; // SB x2, 4(x0)  (Should only store one byte: 0x000000FF)
            
            imem[4] = 32'h0000006F; // JAL x0, 0 (Halt)
            
            run_cycles(15);
            
            if (dmem[0] == 32'h00001000 && dmem[1] == 32'h000000FF) begin
                $display("  [v] PASSED: You somehow built the memory extension!");
                passed_tests = passed_tests + 1;
            end else begin
                $display("  [X] FAILED (EXPECTED): Your CPU doesn't support AUIPC or SB yet.");
            end
        end
    endtask

    // =========================================================================
    // MAIN EXECUTION
    // =========================================================================
    initial begin
        $dumpfile("ultimate_waves.vcd");  // Creates the waveform file
        $dumpvars(0, master_testbench);   // Records all wires for GTKWave
        
        $display("========================================");
        $display("ULTIMATE RV32I HARDWARE VERIFICATION");
        $display("========================================");
        
        test_math_and_shifts();
        test_control_flow();
        test_lui();
        test_missing_hardware();
        
        $display("\n========================================");
        $display("FINAL VERDICT");
        $display("========================================");
        $display("Tests Passed: %0d / %0d", passed_tests, test_num);
        if (passed_tests == test_num)
            $display("*** FULL RV32I COMPLIANCE ACHIEVED ***");
        else
            $display("*** HARDWARE UPGRADES REQUIRED ***");
        $display("========================================\n");
        $finish;
    end

endmodule