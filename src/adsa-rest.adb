with Ada.Directories;
with Ada.Environment_Variables;

with AWS.Client;
with AWS.Default;
with AWS.Headers;
with AWS.Messages;
with AWS.Net.SSL;
with AWS.Response;

with GNATCOLL.JSON;

package body Adsa.REST is

   function Find_CA_Bundle return String is
      use Ada.Directories;
   begin
      if Ada.Environment_Variables.Exists ("SSL_CERT_FILE") then
         return Ada.Environment_Variables.Value ("SSL_CERT_FILE");
      elsif Exists ("/etc/ssl/certs/ca-certificates.crt") then
         --  Debian, Ubuntu, Arch
         return "/etc/ssl/certs/ca-certificates.crt";
      elsif Exists ("/etc/pki/tls/certs/ca-bundle.crt") then
         --  Fedora, RHEL
         return "/etc/pki/tls/certs/ca-bundle.crt";
      elsif Exists ("/etc/ssl/ca-bundle.pem") then
         --  openSUSE
         return "/etc/ssl/ca-bundle.pem";
      elsif Exists ("/etc/ssl/cert.pem") then
         -- macOS, FreeBSD, Alpine
         return "/etc/ssl/cert.pem";
      else
         return "";
      end if;
   end Find_CA_Bundle;

   function Create
     (Token      : String;
      API_Base   : String := Default_API_Base;
      User_Agent : String := Default_User_Agent) return Client is

   begin
      return
        (Token      => To_Unbounded_String (Token),
         API_Base   => To_Unbounded_String (API_Base),
         User_Agent => To_Unbounded_String (User_Agent));
   end Create;

   procedure Create_Message
     (Self : Client; Channel : Types.Snowflake; Content : String)
   is
      use GNATCOLL.JSON;

      Payload : constant JSON_Value := Create_Object;
      Auth    : AWS.Headers.List;
   begin
      Set_Field (Val => Payload, Field_Name => "content", Field => Content);
      AWS.Headers.Add (Auth, "Authorization", "Bot " & To_String (Self.Token));

      declare
         Body_JSON : constant String := Write (Payload);
         Result    : constant AWS.Response.Data :=
           AWS.Client.Post
             (URL          =>
                To_String (Self.API_Base)
                & "/channels/"
                & Types.Image (Channel)
                & "/messages",
              Data         => Body_JSON,
              Content_Type => "application/json",
              Headers      => Auth,
              User_Agent   => To_String (Self.User_Agent));
         Code      : constant AWS.Messages.Status_Code :=
           AWS.Response.Status_Code (Result);
         Answer    : constant String := AWS.Response.Message_Body (Result);
      begin
         if Code not in AWS.Messages.Success then
            raise Discord_Error with AWS.Messages.Image (Code) & ": " & Answer;
         end if;
      end;
   end Create_Message;

begin
   AWS.Net.SSL.Initialize_Default_Config
     (Client_Certificate => "", Trusted_CA_Filename => Find_CA_Bundle);
end Adsa.REST;
