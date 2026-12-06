with Interfaces;

package COBS with SPARK_Mode is

	max_input : constant := 100_000;
	max_output : constant := max_input + max_input / 254 + 1;

	use type Interfaces.Unsigned_8;

	subtype Index is Natural range 0..max_output;

	subtype Byte is Interfaces.Unsigned_8;

	type Byte_Array is array (Index range <>) of Byte;

	function no_zeros(data: Byte_Array) return Boolean is
           (for all i in data'Range => data(i) /= 0);

	function max_encoded_length (l: Natural) return Natural
	is
	          ((l + l/254) + 1)
	with Pre => l <= max_input;

	procedure encode (input: Byte_Array; output: out Byte_Array; length: out Natural) with
		Pre => input'First = 0 and then output'First = 0
			and then input'Length in 1 .. max_input - 1
			and then output'Length > input'Length
			and then output'Length >= max_encoded_length (input'Length),
		Post => length in 1..output'Length
			and then COBS.no_zeros (output (output'First .. output'First + length - 1));


	procedure decode (input: Byte_Array; output: out Byte_Array; length: out Natural) with
		Pre => input'Length > 1,
		Post => length > 0;

end COBS;
