
`timescale 1ns/1ps

module srt2 #(parameter WIDTH = 8) (
    input  logic               clk,
    input  logic               rst_n,
    input  logic               start,
    input  logic signed [WIDTH-1:0] dividend,
    input  logic signed [WIDTH-1:0] divisor,
    output logic signed [WIDTH-1:0] quotient,
    output logic signed [WIDTH-1:0] remainder,
    output logic               done,
    output logic               div_by_zero
);

    typedef enum logic [2:0] {
        IDLE,
        NORMALIZE,
        CALCULATE,
        CORRECT,
        DENORMALIZE,
        DONE
    } state_t;

    state_t state, next_state;

    // Registers
    logic [WIDTH:0]   a_reg, next_a;
    logic [WIDTH-1:0] q_reg, next_q; 
    logic [WIDTH-1:0] m_reg, next_m;
    
    // Redundant Quotient Registers
    logic [WIDTH-1:0] qp_reg, next_qp;
    logic [WIDTH-1:0] qn_reg, next_qn; 
    logic [WIDTH-1:0] q_res_reg, next_q_res; 
    
    // Counters
    logic [$clog2(WIDTH):0] count, next_count;
    logic [$clog2(WIDTH):0] k_reg, next_k; 

    // State Tracking
    logic sign_q, next_sign_q;
    logic sign_r, next_sign_r;
    logic dbz_reg, next_dbz;

    // Combinational signals for ALU logic
    logic [WIDTH:0] m_ext;
    logic [WIDTH:0] shifted_a;
    logic [2:0]     top3;
    logic           q_pos, q_neg, q_zero;
    logic [WIDTH:0] sub_res, add_res;
    logic [WIDTH-1:0] raw_q;

    // Extend M for arithmetic with A
    assign m_ext = {1'b0, m_reg}; 
    
    // Shifted A for the current iteration
    assign shifted_a = {a_reg[WIDTH-1:0], q_reg[WIDTH-1]};
    
    // SRT-2 Quotient Selection Logic (Look at top 3 bits of 2*PR)
    assign top3 = shifted_a[WIDTH:WIDTH-2];
    assign q_pos  = (top3 == 3'b001 || top3 == 3'b010 || top3 == 3'b011); // q_i = +1
    assign q_neg  = (top3 == 3'b100 || top3 == 3'b101 || top3 == 3'b110); // q_i = -1
    assign q_zero = (top3 == 3'b000 || top3 == 3'b111);                   // q_i =  0

    assign sub_res = shifted_a - m_ext;
    assign add_res = shifted_a + m_ext;
    assign raw_q   = qp_reg - qn_reg;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state     <= IDLE;
            a_reg     <= '0;
            q_reg     <= '0;
            m_reg     <= '0;
            qp_reg    <= '0;
            qn_reg    <= '0;
            q_res_reg <= '0;
            count     <= '0;
            k_reg     <= '0;
            sign_q    <= 1'b0;
            sign_r    <= 1'b0;
            dbz_reg   <= 1'b0;
        end else begin
            state     <= next_state;
            a_reg     <= next_a;
            q_reg     <= next_q;
            m_reg     <= next_m;
            qp_reg    <= next_qp;
            qn_reg    <= next_qn;
            q_res_reg <= next_q_res;
            count     <= next_count;
            k_reg     <= next_k;
            sign_q    <= next_sign_q;
            sign_r    <= next_sign_r;
            dbz_reg   <= next_dbz;
        end
    end

    always_comb begin
       
        next_state  = state;
        next_a      = a_reg;
        next_q      = q_reg;
        next_m      = m_reg;
        next_qp     = qp_reg;
        next_qn     = qn_reg;
        next_q_res  = q_res_reg;
        next_count  = count;
        next_k      = k_reg;
        next_sign_q = sign_q;
        next_sign_r = sign_r;
        next_dbz    = dbz_reg;

        
        quotient    = sign_q ? -q_res_reg : q_res_reg;
        remainder   = sign_r ? -a_reg[WIDTH-1:0] : a_reg[WIDTH-1:0];
        done        = 1'b0;
        div_by_zero = dbz_reg;

        case (state)
            IDLE: begin
                if (start) begin
                    if (divisor == 0) begin
                        next_dbz = 1'b1;
                        next_state = DONE;
                    end else begin
                        next_dbz = 1'b0;
                        next_m = divisor[WIDTH-1] ? -divisor : divisor;     
                        next_q = dividend[WIDTH-1] ? -dividend : dividend;  
                        next_a = '0;
                        next_qp = '0;
                        next_qn = '0;
                        next_q_res = '0;
                        next_k = '0;
                        next_count = WIDTH;
                        
                        next_sign_q = dividend[WIDTH-1] ^ divisor[WIDTH-1];
                        next_sign_r = dividend[WIDTH-1]; 
                        
                        next_state = NORMALIZE;
                    end
                end
            end

            NORMALIZE: begin
                
                if (m_reg[WIDTH-1] == 1'b0) begin
                    next_m = m_reg << 1;
                    next_a = {a_reg[WIDTH-1:0], q_reg[WIDTH-1]};
                    next_q = q_reg << 1;
                    next_k = k_reg + 1;
                end else begin
                    next_state = CALCULATE;
                end
            end

            CALCULATE: begin
                next_q = q_reg << 1;
                
               
                if (q_pos) begin
                    next_a = sub_res;
                    next_qp = {qp_reg[WIDTH-2:0], 1'b1};
                    next_qn = {qn_reg[WIDTH-2:0], 1'b0};
                end else if (q_neg) begin
                    next_a = add_res;
                    next_qp = {qp_reg[WIDTH-2:0], 1'b0};
                    next_qn = {qn_reg[WIDTH-2:0], 1'b1};
                end else begin
                    next_a = shifted_a;
                    next_qp = {qp_reg[WIDTH-2:0], 1'b0};
                    next_qn = {qn_reg[WIDTH-2:0], 1'b0};
                end

                next_count = count - 1;
                if (next_count == 0) begin
                    next_state = CORRECT;
                end
            end

            CORRECT: begin
                
                if (a_reg[WIDTH] == 1'b1) begin 
                    next_a = a_reg + m_ext;
                    next_q_res = raw_q - 1;
                end else begin
                    next_q_res = raw_q;
                end
                next_state = DENORMALIZE;
            end

            DENORMALIZE: begin
               
                if (k_reg != 0) begin
                    next_a = {1'b0, a_reg[WIDTH:1]};
                    next_k = k_reg - 1;
                end else begin
                    next_state = DONE;
                end
            end

            DONE: begin
                done = 1'b1;
                
                
                if (!start) begin
                    next_state = IDLE;
                end
            end
            
            default: next_state = IDLE;
        endcase
    end
endmodule