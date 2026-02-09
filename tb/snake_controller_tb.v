
`timescale 1ns / 1ps

module snake_controller_tb;

    reg clk;
    reg reset;
    reg game_tick;
    reg [1:0] direction;

    wire [999:0] snake_x_flat;
    wire [999:0] snake_y_flat;
    wire [6:0] snake_length;
    wire [9:0] food_x;
    wire [9:0] food_y;
    wire [7:0] score;
    wire [7:0] high_score;
    wire game_over;

    wire [9:0] head_x = snake_x_flat[9:0];
    wire [9:0] head_y = snake_y_flat[9:0];

    snake_controller uut (
        .clk(clk),
        .reset(reset),
        .game_tick(game_tick),
        .direction(direction),
        .snake_x_flat(snake_x_flat),
        .snake_y_flat(snake_y_flat),
        .snake_length(snake_length),
        .food_x(food_x),
        .food_y(food_y),
        .score(score),
        .high_score(high_score),
        .game_over(game_over)
    );

    always #5 clk = ~clk;

    task do_tick;
    begin
        @(posedge clk);
        game_tick = 1;
        #20;
        game_tick = 0;
        $display("Time: %t | Head: (%d,%d) | Food: (%d,%d) | Dir: %b | Score: %d | Length: %d | Game Over: %b | High Score: %d",
            $time, head_x, head_y, food_x, food_y, direction, score, snake_length, game_over, high_score);
        #80;
    end
    endtask

    task change_direction(input [1:0] new_dir);
    begin
        direction = new_dir;
        @(posedge clk);
    end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        game_tick = 0;
        direction = 2'b01; // initial RIGHT

        #20;
        reset = 0;
        #30;

        // Start at (40,30)
        // Step 1: go UP to (40,10)
        change_direction(2'b00); // UP
        repeat (20) do_tick();

        // Step 2: go LEFT to (10,10)
        change_direction(2'b11); // LEFT
        repeat (30) do_tick();

        // Wait to allow food to be eaten
        repeat (5) do_tick();

        // Step 3: go RIGHT until wall (x ? 80)
        change_direction(2'b01); // RIGHT
        repeat (70) do_tick();

        #200;
        $stop;
    end

endmodule

