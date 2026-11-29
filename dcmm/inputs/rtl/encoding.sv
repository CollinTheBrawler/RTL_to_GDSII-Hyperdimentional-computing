
// This block is the encoder: it consumes a stream of characters and
//outputs one N-bit text hypervector (textVector)
module encoding(
	letterReady,
	inputLetter,
	textDone,
	textVector,
	clk,
	rst,
        test_si,
        test_se,
        test_so
);
parameter N = 50;
parameter PRECISION_RI = 6; //bit-counter width (enough to count many letters)
parameter MAXLETTERS = 27; //A–Z plus space

input [4 : 0] inputLetter; //5-bit code for the current letter (0..26)
output reg [N-1 : 0] textVector; //final N-bit text hypervector
input clk;
input rst;
input textDone; //control strobes
input letterReady; //control strobes

input test_si,  test_se;
output test_so;

integer j, seed;
reg [N-1 : 0] letterVector;
reg [N-1 : 0] letter_1;
reg [N-1 : 0] letter_2;
reg [N-1 : 0] letter_3; //permutation/binding pipeline
reg [PRECISION_RI-1 : 0] posCounter [N-1 : 0]; //array of per-bit counters (each PRECISION_RI bits wide)
reg [31 : 0] counter; //number of n-grams processed (= total votes per bit before thresholding)
reg [N-1 : 0] letterEncoding [MAXLETTERS-1 : 0]; //Item Memory (IM) mapping letters→random N-bit vectors.
// storing random index hypervectors for symbols
reg [2 : 0] state; //small counter for warm-up???
wire [N-1 : 0] tetagramVector;


// Shift registers and compute tetagram
always @(posedge clk) begin
	if (!rst) begin  // Clear the majority counters, the n-gram shift registers, state, and total count.
		for (j = 0; j < N; j = j + 1) begin
			posCounter[j] <= 0;
		end
		letter_1 <= 0;
		letter_2 <= 0;
		letter_3 <= 0;
		state <= 0;
		counter <= 0;
	end
	else
		if (letterReady) begin

			letter_3 <= letterVector; //accept a new letter when ready
	// Permutation in HDC is often implemented as cyclic shifts.
			letter_2[N-1] <= letter_3[0];
			letter_2[N-2 : 0] <= letter_3[N-1 : 1];

			letter_1[N-1] <= letter_2[0];
			letter_1[N-2 : 0] <= letter_2[N-1 : 1];

			if (state < 3)
				state <= state + 1;
			else begin
				counter <= counter + 1;
				for (j = 0; j < N; j = j + 1)
					if (tetagramVector [j] == 1'b1)
						posCounter[j] <= posCounter[j] + 1;
//counts how many 3-grams were tallied (used as the denominator for thresholding later).
			end
		end
end

assign tetagramVector = letter_3 ^ letter_2 ^ letter_1; // xor

// Do thresholding based on counter values
always @(posedge clk) begin
	if (!rst)
		textVector <= 0;
	else
		if (textDone) begin
			for (j = 0; j < N; j = j + 1) begin
				if (posCounter[j] > (counter >> 1))
					textVector[j] <= 1;
				else
					textVector[j] <= 0;
			end
		end
end

//initial begin (Synchronous memory initialization)
//This block loads the Item Memory (IM) with fixed random hypervectors for each letter (A–Z and space)
always @(posedge clk) begin
	if (!rst) begin
		letterEncoding[ 0] <=500'd0;
		letterEncoding[ 1] <=500'd0;
		letterEncoding[ 2] <=500'd0;
		letterEncoding[ 3] <=500'd0;
		letterEncoding[ 4] <=500'd0;
		letterEncoding[ 5] <=500'd0;
		letterEncoding[ 6] <=500'd0;
		letterEncoding[ 7] <=500'd0;
		letterEncoding[ 8] <=500'd0;
		letterEncoding[ 9] <=500'd0;
		letterEncoding[10] <=500'd0;
		letterEncoding[11] <=500'd0;
		letterEncoding[12] <=500'd0;
		letterEncoding[13] <=500'd0;
		letterEncoding[14] <=500'd0;
		letterEncoding[15] <=500'd0;
		letterEncoding[16] <=500'd0;
		letterEncoding[17] <=500'd0;
		letterEncoding[18] <=500'd0;
		letterEncoding[19] <=500'd0;
		letterEncoding[20] <=500'd0;
		letterEncoding[21] <=500'd0;
		letterEncoding[22] <=500'd0;
		letterEncoding[23] <=500'd0;
		letterEncoding[24] <=500'd0;
		letterEncoding[25] <=500'd0;
		letterEncoding[26] <=500'd0;
	end
	else begin
 letterEncoding[0]  <= 50'b10111010011000111000101010101000010111110110000001;
  letterEncoding[1]  <= 50'b01101101100010110110001010001011000110010110100110;
  letterEncoding[2]  <= 50'b11010100000101011110100001001010100010000111011111;
  letterEncoding[3]  <= 50'b01011011101110010010011101111011000011010101010010;
  letterEncoding[4]  <= 50'b00101011001111101001001010011101010010001110110101;
  letterEncoding[5]  <= 50'b11011100110100101100010101111011010001101010110001;
  letterEncoding[6]  <= 50'b00011001101010111100001011000100111011101000110110;
  letterEncoding[7]  <= 50'b01100001110001111001010001000110100110011011001111;
  letterEncoding[8]  <= 50'b10100101111101011011111001101011101010110000010100;
  letterEncoding[9]  <= 50'b11001010101111000111101010010110001110100011101000;

  letterEncoding[10] <= 50'b01010100101100011100011111011011011110001001011000;
  letterEncoding[11] <= 50'b11100011001011011000100111000010101110110101110011;
  letterEncoding[12] <= 50'b00101110011101001101010010101111001011000101100010;
  letterEncoding[13] <= 50'b10011010100111011110011101110101100011000010011101;
  letterEncoding[14] <= 50'b01000011100011100101110110111010000110010101111110;
  letterEncoding[15] <= 50'b01111011010001001011001100011000101010000011010011;
  letterEncoding[16] <= 50'b11001001101100011101010001101111011000101001110100;
  letterEncoding[17] <= 50'b00101101011011001111110110100100111011011010101000;
  letterEncoding[18] <= 50'b10010110101001010110011001111010011001001011010111;
  letterEncoding[19] <= 50'b11101000011110110100100110010011010111101110100001;

  letterEncoding[20] <= 50'b00100011110101011010110000111110111101101010011100;
  letterEncoding[21] <= 50'b01010011011011001111011001100100011100111101010011;
  letterEncoding[22] <= 50'b11101100111010011010100101110111100001011101010010;
  letterEncoding[23] <= 50'b01001110101010011011110011011001001000111100110110;
  letterEncoding[24] <= 50'b11011001010100110101011011110111000011001000101101;
  letterEncoding[25] <= 50'b00111001111000101010101110010101110101011010001001;
  letterEncoding[26] <= 50'b10100011110111100100101111010011000011010011101110;
end
end

always @(posedge clk) begin
	if (rst) begin
		letterVector <= letterEncoding [inputLetter];
	end
end

endmodule
