with Interfaces;

package Adsa.Types is
   --  ID Discord
   type Snowflake is new Interfaces.Unsigned_64;

   function Image (Id : Snowflake) return String;
end Adsa.Types;
