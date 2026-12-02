with Ada.Strings.Fixed;

package body Adsa.Types is

   function Image (Id : Snowflake) return String
   is (Ada.Strings.Fixed.Trim (Snowflake'Image (Id), Ada.Strings.Both));

end Adsa.Types;
