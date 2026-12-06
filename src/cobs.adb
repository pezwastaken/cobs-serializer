
package body COBS with SPARK_Mode is

   procedure encode (input: Byte_Array; output: out Byte_Array; length: out Natural) is
      code : Index := 1;
      zero_index : Index := 0;
      padding : Natural := 0 with Ghost;
   begin

      output := (others => 1);

      for i in 0 .. input'Length - 1 loop

         declare
            b : constant Byte := input(i);
         begin

            if b = 0 then

               output(zero_index) := Byte (code);
               zero_index := zero_index + code;
               code := 1;
            else

               output(zero_index + code) := b;
               code := code + 1;

               if (code = 255) then
                  output(zero_index) := 255;
                  zero_index := zero_index + code;
                  code := 1;
                  padding := padding + 1;
               end if;

            end if;
         end;

         pragma Loop_Invariant (code in 1 .. 254 );
         pragma Loop_Invariant (no_zeros (output));
         pragma Loop_Invariant (zero_index + code = i + 2 + padding);
         pragma Loop_Invariant (padding * 254 + (code - 1) <= i + 1);

      end loop;

      --  pragma Assert (zero_index + padding < output'Length);

      output (zero_index) := Byte (code);
      length := zero_index + code;

   end encode;


   procedure decode (input: Byte_Array; output: out Byte_Array; length: out Natural) is
      next_zero : Index;
      count : Natural;
   begin

      output := (others => 0);

      -- how many steps before the first 0
      next_zero := Index(input(0));
      count := 0;

      pragma Assert(next_zero > 0);

      for i in 1..input'Last loop

         declare
            b : constant Byte := input(i);
         begin

            next_zero := next_zero - 1;

            if next_zero /= 0 then
               output(count) := b;
            else
               output(count) := 0;
               next_zero := Index(b);
            end if;

            count := count + 1;
            pragma Assert(next_zero /= 0);

         end;

      end loop;

      length := count;

   end decode;

end COBS;

