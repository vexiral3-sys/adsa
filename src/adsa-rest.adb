with AWS.Client;
with AWS.Headers;
with AWS.Messages;
with AWS.Response;
with GNATCOLL.JSON;

package body Adsa.REST is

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
end Adsa.REST;
