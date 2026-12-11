TavernFive = TavernFive or {};
local L = TavernFive.L;

TavernFive.PlaySound = ( C_Sound and C_Sound.PlaySound ) or PlaySound;

local MAX_PLAYERS = 4;
local playerishoster = false;
local takeallowed = {};
local rollallowed = {};
local rollnumber = {};
local playerlist = {};
local dicestore = {};
local rounds = 0;
local score = {};
local dices = {};
local yHost;
local gamestarted = false;
local inviteplayer = nil;
local isSoloGame = false;
local joinPending = false;
local finalResults = {};

local function NormalizeName( rawName )
     if ( not rawName or rawName == "" ) then return nil; end
     local trimmed = strtrim( rawName );
     if ( Ambiguate ) then
          return Ambiguate( trimmed, "none" );
     end
     return trimmed;
end

local function IsKnownPlayer( name )
     if ( not name ) then return false; end
     for i = 1, ( playerlist[ 0 ] or 0 ) do
          if ( playerlist[ i ] == name ) then
               return true;
          end
     end
     return false;
end

function TavernFive:GetGameState()
     return {
          isHost = playerishoster,
          isSolo = isSoloGame,
          host = yHost,
          started = gamestarted,
          playerCount = playerlist[ 0 ] or 0,
          maxPlayers = MAX_PLAYERS,
          players = playerlist,
          rollNumber = rollnumber[ UnitName( "player" ) ] or 0
     };
end

function TavernFive:ShowConnectionFrame()
     if ( TavernFive_core and TavernFive_core:IsShown() ) then
          TavernFive_core:Hide();
     end
     if ( TavernFiveLobbyFrame ) then
          TavernFiveLobbyFrame:Show();
     end
     if ( self.UpdateConnectionUI ) then
          self:UpdateConnectionUI();
     end
end

function TavernFive:ShowGameCard()
     if ( TavernFiveLobbyFrame and TavernFiveLobbyFrame:IsShown() ) then
          TavernFiveLobbyFrame:Hide();
     end
     if ( TavernFive_core ) then
          TavernFive_core:Show();
     end
end

function TavernFive:OnGameCardHide()
     if ( playerishoster or yHost ) then
          self:Game_Exit();
     end
end

function TavernFive:OnLoad( frame )
     frame:RegisterEvent( "ADDON_LOADED" );
     frame:RegisterEvent( "CHAT_MSG_ADDON" );
     SLASH_TFIVE1 = "/tf";
     SLASH_TFIVE2 = "/tfive";
     SlashCmdList[ "TFIVE" ] = function( msg )
          self:Cmd( msg );
     end;
     gamestarted = false;
     inviteplayer = nil;
     playerlist[ 0 ] = 0;
end

function TavernFive:SetUp()
     if ( self.InitUI ) then self:InitUI(); end
     if ( self.InitLobby ) then self:InitLobby(); end

     TavernFiveDB = TavernFiveDB or {};
     TavernFiveDB.minimap = TavernFiveDB.minimap or { hide = false };

     local LDB = LibStub( "LibDataBroker-1.1" );
     local LDBIcon = LibStub( "LibDBIcon-1.0" );

     local broker = LDB:NewDataObject( "TavernFive", {
          type = "launcher",
          icon = "Interface\\Buttons\\UI-GroupLoot-Dice-Up",
          OnClick = function( _, button )
               if ( button == "LeftButton" ) then
                    TavernFive:Cmd( "" );
               end
          end,
          OnTooltipShow = function( tooltip )
               tooltip:AddLine( "Tavern Five" );
               tooltip:AddLine( "Left-click to open Tavern Five", 1, 1, 1 );
          end
     } );

     LDBIcon:Register( "TavernFive", broker, TavernFiveDB.minimap );
end

function TavernFive:OnEvent( frame, event, ... )
     if ( event == "ADDON_LOADED" ) then
          local addonName = ...;
          if ( addonName == "TavernFive" ) then
               self:SetUp();
          end
     elseif ( event == "CHAT_MSG_ADDON" ) then
          local prefix, msg, channel, rawSender = ...;
          local sender = NormalizeName( rawSender );
          if ( not sender ) then return; end

          if ( prefix == "TavernFiveLobby" and self.OnLobbyMessage ) then
               self:OnLobbyMessage( msg, channel, sender );
               return;
          end

          if ( prefix == "tfinvite" ) then
               if ( yHost and yHost ~= UnitName( "player" ) ) then
                    self:Comm( "TavernFive", "cmd#tfinvite,1", "WHISPER", sender );
               elseif ( playerishoster == true ) then
                    self:Comm( "TavernFive", "cmd#tfinvite,2", "WHISPER", sender );
               else
                    self:Print( "info", L[ "TAVERNFIVE_INVITE" ]:format( sender ) );
                    inviteplayer = sender;
                    self:Cmd( "accept" );
               end
          elseif ( prefix == "TavernFive" ) then
               for temp, temp1 in string.gmatch( msg, "([^#]+)#(.*)" ) do
                    if ( temp == "cmd" ) then
                         self:Addonmsg_cmd( temp1, sender );
                    elseif ( temp == "add" and sender == yHost ) then
                         playerlist[ 0 ] = playerlist[ 0 ] + 1;
                         playerlist[ playerlist[ 0 ] ] = temp1;
                         if ( self.UpdateConnectionUI ) then self:UpdateConnectionUI(); end
                    elseif ( temp == "take" and playerishoster and IsKnownPlayer( sender ) ) then
                         self:Take( temp1, sender );
                         self:CheckRoundComplete();
                    elseif ( temp == "store" and playerishoster and IsKnownPlayer( sender ) ) then
                         self:ToggleHoldDie( sender, tonumber( temp1 ) );
                    elseif ( temp == "roll" and playerishoster and IsKnownPlayer( sender ) ) then
                         self:Roll( sender );
                    elseif ( temp == "dcf" and sender == yHost ) then
                         self:Remote_dcf( temp1, sender );
                    elseif ( temp == "ls" and playerishoster and IsKnownPlayer( sender ) ) then
                         self:Print_Scorelist_of( temp1, sender );
                    elseif ( temp == "yourdices" and sender == yHost ) then
                         for temp2, temp3 in string.gmatch( temp1, "(.+)/(.+)" ) do
                              if ( self.UpdateDiceUI ) then self:UpdateDiceUI( tonumber( temp2 ), temp3 ); end
                         end
                    elseif ( temp == "holdstate" and sender == yHost ) then
                         local dIdx, stateFlag = strsplit( "/", temp1 );
                         if ( self.SetDiceHoldVisual ) then
                              self:SetDiceHoldVisual( tonumber( dIdx ), stateFlag == "1" );
                         end
                    elseif ( temp == "header" and sender == yHost ) then
                         local rNum, rUsed = strsplit( "/", temp1 );
                         if ( self.UpdateBoardHeader ) then self:UpdateBoardHeader( tonumber( rNum ), tonumber( rUsed ) ); end
                    elseif ( temp == "scoreupdate" and sender == yHost ) then
                         for rowIdx, pts in string.gmatch( temp1, "(.+)/(.+)" ) do
                              if ( self.UpdateScoreUI ) then self:UpdateScoreUI( tonumber( rowIdx ), pts ); end
                         end
                    elseif ( temp == "result" and sender == yHost and not playerishoster and gamestarted ) then
                         local player, total = strsplit( "/", temp1 );
                         total = tonumber( total );

                         if ( player and player ~= "" and total ) then
                              finalResults[ #finalResults + 1 ] = {
                                   player = player,
                                   total = total
                              };
                         end
                    end
               end
          end
     end
end
function TavernFive:Remote_dcf( temp1, sender )
     if ( sender == yHost ) then
          self:Print( "info", temp1 );
          if ( TavernFive_coreStatus ) then
               TavernFive_coreStatus:SetText( temp1 );
          end
     end
end

function TavernFive:SyncLobbyRosterToClients()
     if ( not playerishoster ) then return; end
     for i = 2, playerlist[ 0 ] do
          self:Comm( "TavernFive", "cmd#clearplayerlist", "WHISPER", playerlist[ i ] );
          for k = 1, playerlist[ 0 ] do
               self:Comm( "TavernFive", "add#" .. playerlist[ k ], "WHISPER", playerlist[ i ] );
          end
     end
end

function TavernFive:RemovePlayerFromGame( leaver )
     local foundIdx;
     for i = 1, ( playerlist[ 0 ] or 0 ) do
          if ( playerlist[ i ] == leaver ) then
               foundIdx = i;
               break;
          end
     end
     if ( not foundIdx ) then return; end

     for i = foundIdx, playerlist[ 0 ] - 1 do
          playerlist[ i ] = playerlist[ i + 1 ];
     end
     playerlist[ playerlist[ 0 ] ] = nil;
     playerlist[ 0 ] = playerlist[ 0 ] - 1;
     dices[ leaver ] = nil;
     dicestore[ leaver ] = nil;
     score[ leaver ] = nil;
     rollallowed[ leaver ] = nil;
     takeallowed[ leaver ] = nil;
     rollnumber[ leaver ] = nil;

     self:Print( "info", leaver .. " left the game." );
     if ( not gamestarted ) then
          self:SyncLobbyRosterToClients();
          if ( self.BroadcastLobbyStatus ) then self:BroadcastLobbyStatus(); end
     elseif ( playerlist[ 0 ] <= 1 ) then
          self:Game_Finished();
     else
          self:CheckRoundComplete();
     end
end

function TavernFive:Addonmsg_cmd( temp1, sender )
     if ( string.find( temp1, "tfinvite,1" ) or string.find( temp1, "tfinvite,2" ) or string.find( temp1, "invitedecline" ) ) then
          self:Print( "info", L[ "TAVERNFIVE_INVITEDECLINE_PLAYERBUSY" ] );
          if ( not playerishoster and yHost == sender ) then
               self:ResetSessionState();
          end
     elseif ( temp1 == "lobbyfull" and sender == yHost ) then
          self:Print( "info", L[ "TAVERNFIVE_LOBBY" ].LOBBY_FULL );
          self:ResetSessionState();
     elseif ( temp1 == "inviteaccept" and playerishoster ) then
          if ( isSoloGame or gamestarted ) then
               self:Comm( "TavernFive", "cmd#tfinvite,2", "WHISPER", sender );
               return;
          end
          if ( playerlist[ 0 ] >= MAX_PLAYERS ) then
               self:Comm( "TavernFive", "cmd#lobbyfull", "WHISPER", sender );
               return;
          end
          if ( not IsKnownPlayer( sender ) ) then
               playerlist[ playerlist[ 0 ] + 1 ] = sender;
               playerlist[ 0 ] = playerlist[ 0 ] + 1;
               self:Print( "info", sender .. L[ "TAVERNFIVE_JOINS_THE_GAME" ] );
               self:SyncLobbyRosterToClients();
               if ( self.BroadcastLobbyStatus ) then self:BroadcastLobbyStatus(); end
          end
     elseif ( temp1 == "guestleft" and playerishoster and IsKnownPlayer( sender ) ) then
          self:RemovePlayerFromGame( sender );
     elseif ( temp1 == "clearplayerlist" and sender == yHost ) then
          joinPending = false;
          playerlist[ 0 ] = 0;
     elseif ( temp1 == "losgayts" and sender == yHost ) then
          joinPending = false;
          self:Started();
     elseif ( temp1 == "newround" and sender == yHost ) then
          if ( self.ResetDiceUI ) then self:ResetDiceUI(); end
     elseif ( temp1 == "gameover" and sender == yHost ) then
          gamestarted = false;
          TavernFive_coreRollBtn:Disable();

          if ( #finalResults > 0 ) then
               table.sort( finalResults, function( a, b )
                    return a.total > b.total;
               end );

               local winners = {};

               for _, result in ipairs( finalResults ) do
                    if ( result.total == finalResults[ 1 ].total ) then
                         winners[ #winners + 1 ] = result.player;
                    end
               end

               self:ShowGameResults( finalResults, winners );
          end
     elseif ( temp1 == "hostclosed" and sender == yHost ) then
          self:Print( "info", L[ "TAVERNFIVE_GAME_CLOSED" ] );
          self:ResetSessionState();
     end
end

function TavernFive:Cmd( rawMsg )
     local msg = strtrim( rawMsg or "" );
     local cmd, rest = msg:match( "^(%S+)%s*(.*)$" );
     cmd = cmd and cmd:lower() or "";

     if ( cmd == "" or cmd == "lobby" ) then
          if ( gamestarted ) then
               self:ShowGameCard();
          elseif ( TavernFiveLobbyFrame and TavernFiveLobbyFrame:IsShown() and cmd == "" ) then
               TavernFiveLobbyFrame:Hide();
          else
               self:ShowConnectionFrame();
          end
     elseif ( cmd == "show" ) then
          if ( gamestarted ) then
               self:ShowGameCard();
          else
               self:ShowConnectionFrame();
          end
     elseif ( cmd == "hide" ) then
          if ( TavernFive_core ) then TavernFive_core:Hide(); end
          if ( TavernFiveLobbyFrame ) then TavernFiveLobbyFrame:Hide(); end
     elseif ( cmd == "roll" ) then
          if ( playerishoster ) then
               self:Roll( UnitName( "player" ) );
          elseif ( yHost ) then
               self:Comm( "TavernFive", "roll#", "WHISPER", yHost );
          end
     elseif ( cmd == "start" ) then
          self:Start();
     elseif ( cmd == "ls" ) then
          local targetPlayer = ( rest ~= "" ) and NormalizeName( rest ) or UnitName( "player" );
          if ( playerishoster ) then
               self:Print_Scorelist_of( targetPlayer, UnitName( "player" ) );
          elseif ( yHost ) then
               self:Comm( "TavernFive", "ls#" .. targetPlayer, "WHISPER", yHost );
          end
     elseif ( cmd == "accept" and inviteplayer ) then
          self:Comm( "TavernFive", "cmd#inviteaccept", "WHISPER", inviteplayer );
          yHost = inviteplayer;
          inviteplayer = nil;
          self:Print( "info", L[ "TAVERNFIVE_INVITE_CONFIRMED" ] );
          self:ShowConnectionFrame();
     elseif ( cmd == "join" and rest ~= "" ) then
          if ( yHost or playerishoster ) then
               self:Print( "info", L[ "TAVERNFIVE_LOBBY" ].ALREADY_IN_GAME );
               return;
          end
          local targetHost = NormalizeName( rest );
          yHost = targetHost;
          joinPending = true;
          self:Comm( "TavernFive", "cmd#inviteaccept", "WHISPER", targetHost );
          if ( self.UpdateConnectionUI ) then self:UpdateConnectionUI(); end
          C_Timer.After( 8, function()
                    if ( joinPending and yHost == targetHost and not playerishoster ) then
                         TavernFive:Print( "info", "No response from " .. targetHost .. "." );
                         TavernFive:ResetSessionState();
                    end
               end
          );
     elseif ( cmd == "new" and yHost == nil ) then
          self:HostGame();
     elseif ( cmd == "solo" and yHost == nil ) then
          self:StartSoloGame();
     elseif ( cmd == "exit" ) then
          self:Game_Exit();
     elseif ( cmd == "help" ) then
          for i = 1, 11 do
               self:Print( "info", L[ "TAVERNFIVE_HELP" ][ i ] );
          end
     elseif ( cmd == "store" and rest ~= "" ) then
          for token in string.gmatch( rest, "%d+" ) do
               local idx = tonumber( token );
               if ( idx and idx >= 1 and idx <= 5 ) then
                    if ( playerishoster ) then
                         self:ToggleHoldDie( UnitName( "player" ), idx );
                    elseif ( yHost ) then
                         self:Comm( "TavernFive", "store#" .. idx, "WHISPER", yHost );
                    end
               end
          end
     elseif ( cmd == "take" and rest ~= "" ) then
          if ( playerishoster ) then
               self:Take( rest, UnitName( "player" ) );
               self:CheckRoundComplete();
          elseif ( yHost ) then
               self:Comm( "TavernFive", "take#" .. rest, "WHISPER", yHost );
          end
     elseif ( cmd == "invite" and rest ~= "" ) then
          if ( gamestarted == true ) then
               self:Print( "info", L[ "TAVERNFIVE_GAMEALREADYSTARTED" ] );
          elseif ( playerishoster == false ) then
               self:Print( "info", L[ "TAVERNFIVE_PLAYERISTNOTHOST" ] );
          else
               local target = NormalizeName( rest );
               self:Comm( "tfinvite", "invite", "WHISPER", target );
               self:Print( "info", L[ "TAVERNFIVE_INVITESEND" ] );
          end
     elseif ( cmd == "scoretest" ) then
          TavernFive:TestGameResults();
     elseif ( cmd == "gametest" ) then
          local c = TavernFive.Comm;
          TavernFive.Comm = function() end;
          local ok, err = pcall( TavernFive.TestGameFinished, TavernFive );
          TavernFive.Comm = c;

          if ( not ok ) then
               geterrorhandler()( err );
          end
     end
end

function TavernFive:ToggleHoldDie( sender, idx )
     if ( not gamestarted or ( rollnumber[ sender ] or 0 ) < 1 ) then
          if ( sender == UnitName( "player" ) ) then
               self:Print( "info", L[ "TAVERNFIVE_HOLDNOTALLOWED" ] );
          else
               self:Comm( "TavernFive", "dcf#" .. L[ "TAVERNFIVE_HOLDNOTALLOWED" ], "WHISPER", sender );
          end
          return;
     end
     if ( dicestore[ sender ] and idx and idx >= 1 and idx <= 5 ) then
          dicestore[ sender ][ idx ] = not dicestore[ sender ][ idx ];
          local isHeld = dicestore[ sender ][ idx ];
          if ( sender == UnitName( "player" ) ) then
               if ( self.SetDiceHoldVisual ) then
                    self:SetDiceHoldVisual( idx, isHeld );
               end
          else
               self:Comm( "TavernFive", "holdstate#" .. idx .. "/" .. ( isHeld and "1" or "0" ), "WHISPER", sender );
          end
     end
end

function TavernFive:Print_Scorelist_of( player, target )
     if ( not score[ player ] ) then return; end
     local lines = {
          L[ "TAVERNFIVE_OWN_LIST" ] .. player,
          L[ "TAVERNFIVE_BEGIN_UPPERSECTION" ]
     };
     local upper = 0;
     for i = 1, 6 do
          local val = math.max( 0, score[ player ][ i ] );
          upper = upper + val;
          lines[ #lines + 1 ] = L[ "TAVERNFIVE_LIST" ][ i ] .. ": " .. score[ player ][ i ];
     end
     if ( score[ player ][ 14 ] > 0 ) then
          upper = upper + 35;
     end
     lines[ #lines + 1 ] = L[ "TAVERNFIVE_LIST" ][ 14 ] .. ": " .. score[ player ][ 14 ];
     lines[ #lines + 1 ] = L[ "TAVERNFIVE_SUM_UPPER" ] .. upper;

     local lower = 0;
     for i = 7, 13 do
          local val = math.max( 0, score[ player ][ i ] );
          lower = lower + val;
          lines[ #lines + 1 ] = L[ "TAVERNFIVE_LIST" ][ i ] .. ": " .. score[ player ][ i ];
     end
     lower = lower + ( score[ player ][ 15 ] or 0 );
     lines[ #lines + 1 ] = L[ "TAVERNFIVE_LIST" ][ 15 ] .. ": " .. ( score[ player ][ 15 ] or 0 );
     lines[ #lines + 1 ] = L[ "TAVERNFIVE_SUM_LOWER" ] .. lower;
     lines[ #lines + 1 ] = L[ "TAVERNFIVE_TOTAL_SCORE" ] .. ( upper + lower );

     for _, line in ipairs( lines ) do
          if ( not target or target == UnitName( "player" ) ) then
               self:Print( "info", line );
          else
               self:Comm( "TavernFive", "dcf#" .. line, "WHISPER", target );
          end
     end
end

function TavernFive:HostGame()
     playerlist = { [ 0 ] = 1, [ 1 ] = UnitName( "player" ) };
     playerishoster = true;
     yHost = UnitName( "player" );
     local _, class = UnitClass( "player" );
     local color = select( 4, GetClassColor( class ) );
     self:Print( "info", ( "|c%s%s|r is hosting this game." ):format( color, yHost ) );
     if ( self.BroadcastLobbyStatus ) then self:BroadcastLobbyStatus(); end
end

function TavernFive:StartSoloGame()
     isSoloGame = true;
     playerlist = { [ 0 ] = 1, [ 1 ] = UnitName( "player" ) };
     playerishoster = true;
     yHost = UnitName( "player" );
     self:Start();
end

function TavernFive:Roll( sender )
     if ( not gamestarted or rollallowed[ sender ] ~= true ) then
          if ( sender == UnitName( "player" ) ) then
               self:Print( "info", L[ "TAVERNFIVE_NO_MORE_ROLLS" ] );
          else
               self:Comm( "TavernFive", "dcf#" .. L[ "TAVERNFIVE_NO_MORE_ROLLS" ], "WHISPER", sender );
          end
          return;
     end
     takeallowed[ sender ] = true;
     rollnumber[ sender ] = rollnumber[ sender ] + 1;
     if ( rollnumber[ sender ] == 3 ) then
          rollallowed[ sender ] = false;
     end
     if ( sender == UnitName( "player" ) ) then
          if ( self.UpdateBoardHeader ) then self:UpdateBoardHeader( rounds, rollnumber[ sender ] ); end
     else
          self:Comm( "TavernFive", "header#" .. rounds .. "/" .. rollnumber[ sender ], "WHISPER", sender );
     end
     for i = 1, 5 do
          if ( dicestore[ sender ][ i ] == false ) then
               dices[ sender ][ i ] = math.random( 6 );
          end
          if ( sender == UnitName( "player" ) ) then
               if ( self.UpdateDiceUI ) then self:UpdateDiceUI( i, dices[ sender ][ i ] ); end
          else
               self:Comm( "TavernFive", "yourdices#" .. i .. "/" .. dices[ sender ][ i ], "WHISPER", sender );
          end
     end
end

function TavernFive:Start()
     if ( gamestarted ) then return; end
     if ( playerishoster == false ) then
          self:Print( "info", L[ "TAVERNFIVE_NORIGHTS" ] );
          return;
     end
     self:SyncLobbyRosterToClients();
     for i = 1, playerlist[ 0 ] do
          dices[ playerlist[ i ] ] = {};
          dicestore[ playerlist[ i ] ] = {};
     end
     rollallowed = {};
     takeallowed = {};
     rollnumber = {};
     for i = 2, playerlist[ 0 ] do
          self:Comm( "TavernFive", "cmd#losgayts", "WHISPER", playerlist[ i ] );
     end
     self:Started();
     self:NewRound();
     if ( not isSoloGame and self.BroadcastLobbyStatus ) then self:BroadcastLobbyStatus(); end
end

function TavernFive:NewRound()
     if ( rounds == 13 ) then
          self:Game_Finished();
          return;
     end
     rounds = rounds + 1;
     for i = 1, playerlist[ 0 ] do
          if ( playerlist[ i ] == UnitName( "player" ) ) then
               if ( self.UpdateBoardHeader ) then self:UpdateBoardHeader( rounds, 0 ); end
               if ( self.ResetDiceUI ) then self:ResetDiceUI(); end
          else
               self:Comm( "TavernFive", "header#" .. rounds .. "/0", "WHISPER", playerlist[ i ] );
               self:Comm( "TavernFive", "cmd#newround", "WHISPER", playerlist[ i ] );
          end
     end
     for i = 1, playerlist[ 0 ] do
          rollallowed[ playerlist[ i ] ] = true;
          rollnumber[ playerlist[ i ] ] = 0;
          for k = 1, 5 do
               dicestore[ playerlist[ i ] ][ k ] = false;
          end
     end
end
function TavernFive:Started()
     finalResults = {};
     for i = 1, playerlist[ 0 ] do
          takeallowed[ playerlist[ i ] ] = false;
          score[ playerlist[ i ] ] = {};
          for k = 1, 15 do
               score[ playerlist[ i ] ][ k ] = ( k == 15 ) and 0 or -1;
          end
     end
     if ( self.ResetScorecardUI ) then self:ResetScorecardUI(); end
     rounds = 0;
     gamestarted = true;
     self:ShowGameCard();
     self:Print( "info", L[ "TAVERNFIVE_GAMESTARTED" ] );
end

function TavernFive:CheckRoundComplete()
     for i = 1, playerlist[ 0 ] do
          local p = playerlist[ i ];
          local filled = 0;
          for k = 1, 13 do
               if ( score[ p ][ k ] > -1 ) then
                    filled = filled + 1;
               end
          end
          if ( filled < rounds ) then return; end
     end
     self:NewRound();
end

function TavernFive:Take( entry, sender )
     if ( not gamestarted or takeallowed[ sender ] ~= true ) then
          if ( sender == UnitName( "player" ) ) then
               self:Print( "info", L[ "TAVERNFIVE_TAKENOTALLOWED" ] );
          else
               self:Comm( "TavernFive", "dcf#" .. L[ "TAVERNFIVE_TAKENOTALLOWED" ], "WHISPER", sender );
          end
          return;
     end
     local category;
     for i = 1, 13 do
          if ( entry == L[ "TAVERNFIVE_LIST" ][ i ] ) then
               category = i;
               break;
          end
     end
     if ( not category or score[ sender ][ category ] ~= -1 ) then
          if ( sender == UnitName( "player" ) ) then
               self:Print( "info", L[ "TAVERNFIVE_INVALID_SELECTION" ] );
          else
               self:Comm( "TavernFive", "dcf#" .. L[ "TAVERNFIVE_INVALID_SELECTION" ], "WHISPER", sender );
          end
          return;
     end

     local counts = self:SortDices( sender );
     local face;
     for i = 1, 6 do
          if ( counts[ i ] == 5 ) then
               face = i;
               break;
          end
     end
     local joker = face and score[ sender ][ 12 ] >= 0;
     if ( joker ) then
          local valid = true;
          if ( score[ sender ][ face ] == -1 ) then
               valid = ( category == face );
          elseif ( category <= 6 ) then
               for i = 7, 13 do
                    if ( score[ sender ][ i ] == -1 ) then
                         valid = false;
                         break;
                    end
               end
          end
          if ( not valid ) then
               if ( sender == UnitName( "player" ) ) then
                    self:Print( "info", L[ "TAVERNFIVE_JOKER_RULE" ] );
               else
                    self:Comm( "TavernFive", "dcf#" .. L[ "TAVERNFIVE_JOKER_RULE" ], "WHISPER", sender );
               end
               return;
          end
          if ( score[ sender ][ 12 ] == 50 ) then
               score[ sender ][ 15 ] = score[ sender ][ 15 ] + 100;
               self:NotifyScore( sender, 15, score[ sender ][ 15 ] );
          end
     end
     if ( category <= 6 ) then
          self:UpperSection( category, sender );
     else
          self:LowerSection( category, sender, joker );
     end
end

function TavernFive:NotifyScore( player, rowIdx, points )
     if ( player == UnitName( "player" ) ) then
          if ( self.UpdateScoreUI ) then self:UpdateScoreUI( rowIdx, points ); end
     else
          self:Comm( "TavernFive", "scoreupdate#" .. rowIdx .. "/" .. points, "WHISPER", player );
     end
end

function TavernFive:UpperSection( temp, player )
     takeallowed[ player ] = false;
     rollallowed[ player ] = false;
     local temp1 = self:SortDices( player );
     score[ player ][ temp ] = temp1[ temp ] * temp;
     self:NotifyScore( player, temp, score[ player ][ temp ] );
     if ( player == UnitName( "player" ) and self.ResetDiceUI ) then self:ResetDiceUI(); end
     local sum = 0;
     for i = 1, 6 do
          if ( score[ player ][ i ] > -1 ) then
               sum = sum + score[ player ][ i ];
          end
     end
     score[ player ][ 14 ] = ( sum >= 63 ) and 35 or 0;
end

function TavernFive:LowerSection( temp, player, joker )
     takeallowed[ player ] = false;
     rollallowed[ player ] = false;
     local counts = self:SortDices( player );
     if ( temp == 7 or temp == 8 ) then
          local needed = ( temp == 7 ) and 3 or 4;
          local matched = false;
          for i = 1, 6 do
               if ( counts[ i ] >= needed ) then matched = true; end
          end
          score[ player ][ temp ] = 0;
          if ( matched ) then
               for i = 1, 5 do
                    score[ player ][ temp ] = score[ player ][ temp ] + dices[ player ][ i ];
               end
          end
     elseif ( temp == 9 ) then
          local pair, triple = false, false;
          for i = 1, 6 do
               if ( counts[ i ] == 2 ) then pair = true; end
               if ( counts[ i ] == 3 ) then triple = true; end
          end
          score[ player ][ 9 ] = ( joker or ( pair and triple ) ) and 25 or 0;
     elseif ( temp == 10 or temp == 11 ) then
          local run, longest = 0, 0;
          for i = 1, 6 do
               if ( counts[ i ] > 0 ) then
                    run = run + 1;
                    longest = math.max( longest, run );
               else
                    run = 0;
               end
          end
          score[ player ][ temp ] = ( temp == 10 )
               and ( ( joker or longest >= 4 ) and 30 or 0 )
               or  ( ( joker or longest >= 5 ) and 40 or 0 );
     elseif ( temp == 12 ) then
          local matched = false;
          for i = 1, 6 do
               if ( counts[ i ] == 5 ) then matched = true; end
          end
          score[ player ][ 12 ] = matched and 50 or 0;
     elseif ( temp == 13 ) then
          score[ player ][ 13 ] = 0;
          for i = 1, 5 do
               score[ player ][ 13 ] = score[ player ][ 13 ] + dices[ player ][ i ];
          end
     end
     self:NotifyScore( player, temp, score[ player ][ temp ] );
     if ( player == UnitName( "player" ) and self.ResetDiceUI ) then self:ResetDiceUI(); end
end

function TavernFive:SortDices( player )
     local temp = {};
     for i = 1, 6 do
          temp[ i ] = 0;
          for k = 1, 5 do
               if ( dices[ player ][ k ] == i ) then
                    temp[ i ] = temp[ i ] + 1;
               end
          end
     end
     return temp;
end

function TavernFive:Game_Finished()
     local results = {};
     for i = 1, playerlist[ 0 ] do
          local player = playerlist[ i ];
          local total = 0;
          for k = 1, 15 do
               total = total + math.max( 0, score[ player ][ k ] );
          end
          results[ #results + 1 ] = { player = player, total = total };
     end
     table.sort( results, function( a, b ) return a.total > b.total; end );
     local winners = {};
     for i, result in ipairs( results ) do
          if ( result.total == results[ 1 ].total ) then
               winners[ #winners + 1 ] = result.player;
          end
          local message = ( "%s : %s" ):format( result.player, result.total );
          self:Print( "info", message );
          for j = 2, playerlist[ 0 ] do
               self:Comm( "TavernFive", "dcf#" .. message, "WHISPER", playerlist[ j ] );
               self:Comm( "TavernFive", "result#" .. result.player .. "/" .. result.total, "WHISPER", playerlist[ j ] );
          end
     end
     local message = "Finished! Winner(s): " .. table.concat( winners, ", " );
     self:Print( "info", message );
     for i = 2, playerlist[ 0 ] do
          self:Comm( "TavernFive", "dcf#" .. message, "WHISPER", playerlist[ i ] );
          self:Comm( "TavernFive", "cmd#gameover", "WHISPER", playerlist[ i ] );
     end
     gamestarted = false;
     if ( TavernFive_coreStatus ) then TavernFive_coreStatus:SetText( message ); end
     if ( TavernFive_coreRollBtn ) then TavernFive_coreRollBtn:Disable(); end

     -- change to winner display
     if ( not isSoloGame ) then
          self:ShowGameResults( results, winners );
     end
end

function TavernFive:Print( action, msg )
     if ( action == "bug" ) then
          return;
     elseif ( action == "info" ) then
          DEFAULT_CHAT_FRAME:AddMessage( ( "[|cffB388FFTavern Five|r] %s" ):format( msg ) );
     end
end

function TavernFive:ResetSessionState()
     playerishoster = false;
     gamestarted = false;
     isSoloGame = false;
     joinPending = false;
     finalResults = {};
     takeallowed = {};
     rollallowed = {};
     rollnumber = {};
     playerlist = { [ 0 ] = 0 };
     dicestore = {};
     score = {};
     dices = {};
     yHost = nil;
     inviteplayer = nil;
     rounds = 0;
     if ( TavernFiveHelpFrame and TavernFiveHelpFrame:IsShown() ) then
          TavernFiveHelpFrame:Hide();
     end
     if ( self.ResetDiceUI ) then self:ResetDiceUI(); end
     self:ShowConnectionFrame();
end

function TavernFive:Game_Exit()
     if ( playerishoster ) then
          for i = 2, ( playerlist[ 0 ] or 0 ) do
               self:Comm( "TavernFive", "cmd#hostclosed", "WHISPER", playerlist[ i ] );
          end
          if ( not isSoloGame and self.BroadcastLobbyClose ) then self:BroadcastLobbyClose(); end
     elseif ( yHost ) then
          self:Comm( "TavernFive", "cmd#guestleft", "WHISPER", yHost );
     end
     self:ResetSessionState();
end

function TavernFive:TestGameFinished()
     if ( gamestarted or playerishoster or yHost ) then return; end

     playerishoster = true;
     isSoloGame = false;
     yHost = UnitName( "player" );

     playerlist = {
          [ 0 ] = 4,
          [ 1 ] = yHost,
          [ 2 ] = "Player Two",
          [ 3 ] = "Player Three",
          [ 4 ] = "Player Four"
     };

     self:Started();

     for i = 1, playerlist[ 0 ] do
          for k = 1, 13 do
               score[ playerlist[ i ] ][ k ] = math.random( 5, 25 );
          end

          score[ playerlist[ i ] ][ 14 ] = 0;
          score[ playerlist[ i ] ][ 15 ] = 0;
     end

     rounds = 13;

     self:UpdateGameStatus();
     self:Game_Finished();
end