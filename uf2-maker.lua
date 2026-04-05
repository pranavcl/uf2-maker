-- Constants
USAGE_TEXT = [[Usage: ./uf2-maker in.bin TARGET_ADDRESS [-o out.uf2]

uf2-maker is a utility for making a UF2 file out of a binary
file.

Example:
lua uf2-maker.lua in.bin 0x10000000 -o prog.uf2]]

UF2_BLOCK_LIMIT = 256

FAMILY_ID = {0xE4, 0x8B, 0xFF, 0x56}

-- Function to convert decimal to binary: for debugging only
function tobinary(num)
	if num == 0 then return 0 end

	bin = 0

	digits = math.floor(math.log(num)/math.log(2)) + 1

	while digits ~= 0 do
		bin = (bin * 10) + math.floor(num / (2^(digits-1)))
		num = num % 2^(digits-1)

		digits = digits - 1
	end

	return bin
end

-- Helper function: reverse a table
function reverse(tbl)
	for i=1, math.floor(#tbl/2) do
		swap = tbl[i]
		tbl[i] = tbl[#tbl-i+1] 
		tbl[#tbl-i+1] = swap
	end

	return tbl
end

-- Function to turn a number into a byte table
function to_bytes(num, size)
	local bytes = {}

	BITS_PER_BYTE = 2^8

	while num ~= 0 do
		bytes[#bytes+1] = num % BITS_PER_BYTE
		num = math.floor(num / BITS_PER_BYTE)
	end

	-- Size
	if size ~= nil then
		while #bytes < size do
			bytes[#bytes+1] = 0
		end
	end

	return reverse(bytes)
end

-- Function to write a table of bytes to a file
function write_bytes(file, bytes)
	for i = 1, #bytes do
		-- print(bytes[i])
		file:write(string.char(bytes[i]))
	end
end

-- Main function: Entry point
function main()
	if #arg < 2 then
		print(USAGE_TEXT)
		return
	end

	input = arg[1]

	TARGET_ADDRESS = tonumber(arg[2])
	if TARGET_ADDRESS == nil then
		print("Please enter a valid target address.")
		return
	end

	output = "out.uf2"

	if #arg > 2 then
		if arg[3] ~= "-o" then
			print(USAGE_TEXT)	
			return
		elseif arg[4] == nil then
			print("Please specify the name of the output file.")
			return
		else
			output = arg[4]
		end
	end

	input_file = io.open(input, "rb")
	if input_file == nil then
		print("Input file does not exist.")
		return
	end

	output_file = io.open(output, "wb")
	if output_file == nil then
		print("Failed to open output file.")
		return
	end

	contents = input_file:read("*all")
	TOTAL_BLOCKS = math.floor(#contents/UF2_BLOCK_LIMIT)+1

	bytelim = UF2_BLOCK_LIMIT

	i = 1
	while true do
		bytes = {}

		while i <= math.min(bytelim, #contents) do
			bytes[#bytes+1] = string.byte(contents, i)
			i = i + 1
		end

		block_no = math.floor(bytelim/UF2_BLOCK_LIMIT)-1

		print("Writing block " .. block_no .. " of size " .. UF2_BLOCK_LIMIT)

		-- Construct block
		MAGIC_0   = {0x55, 0x46, 0x32, 0x0A}
		MAGIC_1   = {0x57, 0x51, 0x5D, 0x9E}
		FLAGS     = {0x00, 0x00, 0x00, 0x00}
		MAGIC_END = {0x30, 0x6F, 0xB1, 0x0A}

		write_bytes(output_file, MAGIC_0) -- Magic start 0
		write_bytes(output_file, MAGIC_1) -- Magic start 1
		write_bytes(output_file, FLAGS)   -- Flags
		write_bytes(output_file, reverse(to_bytes(TARGET_ADDRESS, 4))) -- Target Address

		write_bytes(output_file, to_bytes(UF2_BLOCK_LIMIT, 4)) -- Payload size
		write_bytes(output_file, to_bytes(block_no, 4)) -- Block number
		write_bytes(output_file, reverse(to_bytes(TOTAL_BLOCKS, 4))) -- Total blocks
		write_bytes(output_file, FAMILY_ID) -- Family ID

		write_bytes(output_file, bytes) -- Data

		-- Padding

		padding_req = 512 - (4 + 4 + 4 + 4 + 4 + 4 + 4 + 4 + #bytes) - 4

		for i = 1, padding_req do
			output_file:write(string.char(0))
		end

		write_bytes(output_file, MAGIC_END) -- Magic end

		if #bytes < 256 then
			break
		else
			bytelim = bytelim + UF2_BLOCK_LIMIT
		end
	end

	print("All blocks written to " .. output .. "!")
end

main()

