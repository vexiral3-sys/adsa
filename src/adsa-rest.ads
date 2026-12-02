private with Ada.Strings.Unbounded;
with Adsa.Types; use Adsa.Types;
with Adsa_Config;

package Adsa.REST is

   Default_API_Base : constant String := "https://discord.com/api/v10";

   --  https://docs.discord.com/developers/reference#user-agent
   Default_User_Agent : constant String :=
     "DiscordBot (https://github.com/vexiral3-sys/adsa, "
     & Adsa_Config.Crate_Version
     & ")";

   type Client is tagged private;

   function Create
     (Token      : String;
      API_Base   : String := Default_API_Base;
      User_Agent : String := Default_User_Agent) return Client;

   --  POST /channels/{channel.id}/messages
   --  Raises Discord_Error if Discord returns an error
   procedure Create_Message
     (Self : Client; Channel : Types.Snowflake; Content : String);

private
   use Ada.Strings.Unbounded;

   type Client is tagged record
      Token      : Unbounded_String;
      API_Base   : Unbounded_String;
      User_Agent : Unbounded_String;
   end record;

end Adsa.REST;
