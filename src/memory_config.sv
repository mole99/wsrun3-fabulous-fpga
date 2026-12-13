// SPDX-FileCopyrightText: © 2026 Leo Moser <leo.moser@pm.me>
// SPDX-License-Identifier: Apache-2.0

// Please note that this is a test module
// hardcoded just for this fabric.
// It should not be used for other fabrics as is.

module memory_config #(
    parameter NUM_MEMORIES = 1,
    
    parameter MEMORY_DATA_WIDTH = 8,
    parameter MEMORY_ADDR_WIDTH = 8,
    
    parameter [4:0] X_COORDS [NUM_MEMORIES-1:0] = '{0},
    parameter [4:0] Y_COORDS [NUM_MEMORIES-1:0] = '{0}
)(
    input logic clk_i,
    input logic rst_ni,

    // Coordinates
    input logic [4:0] memory_coord_x_i,
    input logic [4:0] memory_coord_y_i,
    input logic       memory_coord_valid_i,
    
    // Data
    input logic [30:0] memory_data_i,
    // Note that memory_data_valid_i needs to go low
    // for at least one cycle before the next data value.
    input logic        memory_data_valid_i,
    
    // Output ports to memories
    output logic [NUM_MEMORIES-1:0] sram_config_enable_o,
    output logic sram_config_sample_o,
    output logic [MEMORY_ADDR_WIDTH-1:0] sram_config_address_o,
    output logic [MEMORY_DATA_WIDTH-1:0] sram_config_data_o
);
    
    logic [MEMORY_ADDR_WIDTH-1:0] counter;
    logic [NUM_MEMORIES-1:0] sram_selected;
    
    logic [MEMORY_DATA_WIDTH-1:0] data;
    
    // To prevent setup/hold violations at the SRAMs,
    // the sample signal goes high inbetween the two
    // cycles when data is valid.
    logic sample, sample_d;
    
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            counter <= '0;
            for (int i=0; i<NUM_MEMORIES; i++) begin
                sram_selected[i] <= 1'b0;
            end
            sample <= 1'b1;
            sample_d <= 1'b1;
            data <= '0;
        end else begin
            // Delay sample_d
            sample_d <= sample;
        
            // By default sample is 1, ensures
            // there's a transition when it's set to 0
            sample <= 1'b1;
            
            // Only change the address a cycle after sample goes high
            if (sample_d == 1'b0 && sample == 1'b1) begin
                counter <= counter + 1;
            end
        
            // Memory selection
            if (memory_coord_valid_i) begin
                // New memory selected, reset counter
                counter <= '0;
                for (int i=0; i<NUM_MEMORIES; i++) begin
                    sram_selected[i] <= 1'b0;
                end
                // Find the SRAM that is selected, last one wins
                for (int i=0; i<NUM_MEMORIES; i++) begin
                    sram_selected[i] <= 1'b0;
                    if (memory_coord_x_i == X_COORDS[i] && memory_coord_y_i == Y_COORDS[i]) begin
                        sram_selected[i] <= 1'b1;
                    end
                end
            end
            
            // Store the data, and set sample low
            // in order to start the transition
            if (memory_data_valid_i) begin
                data <= memory_data_i;
                sample <= 1'b0;
            end
        end
    end
    
    assign sram_config_address_o = counter;
    assign sram_config_data_o = data;
    assign sram_config_sample_o = sample;
    
    generate
    for (genvar i=0; i<NUM_MEMORIES; i++) begin
        assign sram_config_enable_o[i] = sram_selected[i];
    end
    endgenerate
    
endmodule
