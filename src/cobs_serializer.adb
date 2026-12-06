with Ada.Text_IO;
with COBS; use COBS;

procedure Cobs_Serializer is

   function is_space (char: Character) return Boolean is
      (char = ' ' or else char = ASCII.HT or else char = ASCII.CR);

   procedure read_file (name: String; buffer: in out Byte_Array; count: out Natural) is
      file : Ada.Text_IO.File_Type;
   begin

      count := 0;
      Ada.Text_IO.Open(file, Ada.Text_IO.In_File, name);
      while not Ada.Text_IO.End_Of_File (file) loop

         declare
            line : constant String := Ada.Text_IO.Get_Line (file);
            i : Integer := line'First;
            tmp : String(1..2);
         begin

            while i <= line'Last loop

               if is_space(line (i)) then
                  i := i + 1;
               else
                  tmp(1) := line(i);
                  i := i + 1;

                  if is_space(line(i)) then
                     raise Constraint_Error with "expected two hex digits";
                  end if;

                  tmp(2) := line(i);
                  i := i + 1;

                  buffer(count) := Byte'Value ("16#" & tmp & "#");
                  count := count + 1;

               end if;

            end loop;

         end;

      end loop;

      Ada.Text_IO.Close (file);

   end read_file;


   --  input_1 : constant Byte_Array := (16#11#, 16#12#, 16#13#);

   file_name : constant String := "input.txt";

   input_1 : Byte_Array (0 .. max_input - 1) := (others => 0);
   input_length : Natural := 0;

   round_trip: Byte_Array (0 .. max_input - 1) := (others => 0);
   round_trip_length : Natural := 0;

begin

   Ada.Text_IO.Put_Line ("reading file: " & file_name & ASCII.LF);

   read_file (name => file_name, buffer => input_1, count => input_length);

   for i in 0..input_length - 1 loop
      Ada.Text_IO.Put (Byte'Image ( input_1(i)));
   end loop;

   Ada.Text_IO.New_Line;

   if input_length = 0 then
      raise Constraint_Error with "input length is 0";
   end if;

   declare
      output_buffer : Byte_Array (0..max_encoded_length (input_length) - 1);
      output_length : Natural := 0;
   begin


      encode(input_1 (0..input_length - 1), output_buffer, output_length);

      Ada.Text_IO.Put_Line (ASCII.LF & "encoded buffer is: ");
      for i in 0..output_length - 1 loop
         Ada.Text_IO.Put (Integer'Image ( Integer (output_buffer(i))));
      end loop;

      decode(output_buffer(0..output_length - 1), round_trip, round_trip_length);
      Ada.Text_IO.Put_Line (ASCII.LF & "round trip length is: " & Natural'Image(round_trip_length));

      Ada.Text_IO.Put_Line (ASCII.LF & "round trip buffer is: ");
      for i in 0..round_trip_length - 1 loop
         Ada.Text_IO.Put (Byte'Image ( round_trip(i)));
      end loop;


   end;

end Cobs_Serializer;

