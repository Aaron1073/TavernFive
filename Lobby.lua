local LOBBY_CHANNEL = "TavernFiveLobby";
local STALE_SECONDS = 35;
local ADVERTISE_INTERVAL = 15;
local MAX_LOBBY_ROWS = 5;

local discoveredGames = {};
local selectedHost = nil;
local advertiseTicker = nil;

local function SupportsCustomAddonChannels()
     local buildNum = select( 4, GetBuildInfo() );
     if ( buildNum == 16001 ) then
          return true;
     end
     if ( WOW_PROJECT_ID and WOW_PROJECT_MAINLINE and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE ) then
          return true;
     end
     return false;
end

function TavernFive:InitLobby()
     local L = TavernFive.L[ "TAVERNFIVE_LOBBY" ];
     if ( TavernFiveLobbyFrame.SetTitle ) then
          TavernFiveLobbyFrame:SetTitle( L.TITLE );
     elseif ( TavernFiveLobbyFrameTitleText ) then
          TavernFiveLobbyFrameTitleText:SetText( L.TITLE );
     end
     if ( TavernFiveLobbyFrame.SetPortraitToAsset ) then
          TavernFiveLobbyFrame:SetPortraitToAsset( "Interface\\Buttons\\UI-GroupLoot-Dice-Up" );
     elseif ( TavernFiveLobbyFramePortrait ) then
          SetPortraitToTexture( TavernFiveLobbyFramePortrait, "Interface\\Buttons\\UI-GroupLoot-Dice-Up" );
     end

     local portrait = TavernFiveLobbyFrame.PortraitContainer and TavernFiveLobbyFrame.PortraitContainer.portrait or TavernFiveLobbyFramePortrait;

     if ( portrait ) then
          local portraitParent = portrait:GetParent();
          local portraitMask = portraitParent.CircleMask or TavernFiveLobbyFrame.CircleMask;

          if ( portraitMask ) then
               local portraitBg = portraitParent:CreateTexture( nil, "BACKGROUND" );
               portraitBg:SetAllPoints( portrait );
               portraitBg:SetColorTexture( 0, 0, 0, 1 );
               portraitBg:AddMaskTexture( portraitMask );
          end
     end

     TavernFiveLobbyFrameSubTitle:SetText( L.AVAILABLE );
     TavernFiveLobbyListInsetColHost:SetText( L.COL_HOST );
     TavernFiveLobbyListInsetColPlayers:SetText( L.COL_PLAYERS );
     TavernFiveLobbyListInsetColStatus:SetText( L.COL_STATUS );
     TavernFiveLobbyHostBtn:SetText( L.BTN_HOST );
     TavernFiveLobbyJoinBtn:SetText( L.BTN_JOIN );
     TavernFiveLobbyRefreshBtn:SetText( L.BTN_REFRESH );

     for i = 1, MAX_LOBBY_ROWS do
          local row = CreateFrame( "Button", "TavernFiveLobbyRow" .. i, TavernFiveLobbyListInset, "TavernFiveLobbyRowTemplate", i );
          row:SetPoint( "TOPLEFT", TavernFiveLobbyListInset, "TOPLEFT", 6, -26 - ( i - 1 ) * 22 );
          row:Hide();
     end

     if ( SupportsCustomAddonChannels() ) then
          C_Timer.After( 2, function()
                                 JoinTemporaryChannel( LOBBY_CHANNEL );
                            end );
     end

     C_Timer.NewTicker( 5, function()
                                TavernFive:PruneStaleGames();
                           end );
     self:UpdateConnectionUI();
end

function TavernFive:UpdateConnectionUI()
     local state = self:GetGameState();
     if ( TavernFiveLobbyFrameStatus ) then
          if ( state.isHost ) then
               local tag = state.started and "In Progress" or "Waiting for players";
               TavernFiveLobbyFrameStatus:SetText( ( "Hosting (%d/%d) - %s" ):format( state.playerCount, state.maxPlayers, tag ) );
          elseif ( state.host ) then
               TavernFiveLobbyFrameStatus:SetText( "Connected to " .. state.host );
          else
               TavernFiveLobbyFrameStatus:SetText( "Not Connected" );
          end
     end

     if ( TavernFiveLobbyPlayersInsetHeader ) then
          TavernFiveLobbyPlayersInsetHeader:SetText( ( "Connected Players (%d/%d)" ):format( state.playerCount, state.maxPlayers ) );
          for i = 1, 4 do
               local slot = _G[ "TavernFiveLobbyPlayersInsetSlot" .. i ];
               local name = state.players[ i ];
               if ( slot ) then
                    if ( name ) then
                         local role = ( i == 1 ) and " |cffFFD100(Host)|r" or "";
                         slot:SetText( i .. ". " .. name .. role );
                    else
                         slot:SetText( i .. ". |cff666666Empty seat|r" );
                    end
               end
          end
     end

     if ( TavernFiveLobbyStartBtn ) then
          if ( state.isHost and not state.started ) then
               TavernFiveLobbyStartBtn:Enable();
          else
               TavernFiveLobbyStartBtn:Disable();
          end
     end
     if ( TavernFiveLobbyLeaveBtn ) then
          if ( state.isHost or state.host ) then
               TavernFiveLobbyLeaveBtn:Enable();
          else
               TavernFiveLobbyLeaveBtn:Disable();
          end
     end
end

function TavernFive:SendLobbyBroadcast( payload )
     if ( SupportsCustomAddonChannels() ) then
          local id = GetChannelName( LOBBY_CHANNEL );
          if ( not id or id == 0 ) then
               JoinTemporaryChannel( LOBBY_CHANNEL );
               id = GetChannelName( LOBBY_CHANNEL );
          end
          if ( id and id > 0 ) then
               self:Comm( LOBBY_CHANNEL, payload, "CHANNEL", id );
          end
     end
     if ( IsInGuild() ) then
          self:Comm( LOBBY_CHANNEL, payload, "GUILD", UnitName( "player" ) );
     end
     if ( IsInGroup() ) then
          local chatType = IsInRaid() and "RAID" or "PARTY";
          self:Comm( LOBBY_CHANNEL, payload, chatType, UnitName( "player" ) );
     end
end

function TavernFive:BroadcastLobbyStatus()
     self:UpdateConnectionUI();
     local state = self:GetGameState();
     if ( not state.isHost or state.isSolo ) then
          return;
     end
     if ( state.started ) then
          self:BroadcastLobbyClose();
          return;
     end
     local payload = ( "ADV#%d#%d#WAITING" ):format( state.playerCount, state.maxPlayers );
     self:SendLobbyBroadcast( payload );

     if ( not advertiseTicker ) then
          advertiseTicker = C_Timer.NewTicker( ADVERTISE_INTERVAL, function()
                                                                      local s = TavernFive:GetGameState();
                                                                      if ( s.isHost and not s.isSolo and not s.started ) then
                                                                           TavernFive:BroadcastLobbyStatus();
                                                                      elseif ( advertiseTicker ) then
                                                                           advertiseTicker:Cancel();
                                                                           advertiseTicker = nil;
                                                                      end
                                                                 end );
     end
end
function TavernFive:BroadcastLobbyClose()
     if ( advertiseTicker ) then
          advertiseTicker:Cancel();
          advertiseTicker = nil;
     end
     self:SendLobbyBroadcast( "CLOSE" );
end

function TavernFive:RefreshLobby()
     self:PruneStaleGames();
     self:SendLobbyBroadcast( "SCAN" );
     self:RenderLobbyList();
     self:UpdateConnectionUI();
end

function TavernFive:OnLobbyMessage( msg, channel, sender )
     local state = self:GetGameState();
     if ( msg == "SCAN" ) then
          if ( state.isHost and not state.isSolo and not state.started ) then
               self:BroadcastLobbyStatus();
          end
          return;
     elseif ( msg == "CLOSE" ) then
          discoveredGames[ sender ] = nil;
          if ( selectedHost == sender ) then
               selectedHost = nil;
          end
          self:RenderLobbyList();
          return;
     end

     local cmd, cur, maxP, status = strsplit( "#", msg );
     if ( cmd == "ADV" ) then
          if ( status == "PLAYING" ) then
               discoveredGames[ sender ] = nil;
          else
               discoveredGames[ sender ] = {
                    host = sender,
                    current = tonumber( cur ) or 1,
                    max = tonumber( maxP ) or 4,
                    status = status or "WAITING",
                    lastSeen = GetTime()
               };
          end
          self:RenderLobbyList();
     end
end

function TavernFive:PruneStaleGames()
     local now = GetTime();
     local changed = false;
     for host, info in pairs( discoveredGames ) do
          if ( ( now - info.lastSeen ) > STALE_SECONDS ) then
               discoveredGames[ host ] = nil;
               if ( selectedHost == host ) then
                    selectedHost = nil;
               end
               changed = true;
          end
     end
     if ( changed ) then
          self:RenderLobbyList();
     end
end

function TavernFive:RenderLobbyList()
     local L = TavernFive.L[ "TAVERNFIVE_LOBBY" ];
     local list = {};
     for _, info in pairs( discoveredGames ) do
          list[ #list + 1 ] = info;
     end
     table.sort( list, function( a, b )
                            return a.host < b.host;
                       end );

     TavernFiveLobbyFrameFoundText:SetText( L.GAMES_FOUND:format( #list ) );

     for i = 1, MAX_LOBBY_ROWS do
          local row = _G[ "TavernFiveLobbyRow" .. i ];
          local item = list[ i ];
          if ( item ) then
               local seats = item.max - item.current;
               row.hostName = item.host;
               _G[ "TavernFiveLobbyRow" .. i .. "Host" ]:SetText( item.host );
               _G[ "TavernFiveLobbyRow" .. i .. "Players" ]:SetText( ( "%d/%d (%d)" ):format( item.current, item.max, seats ) );
               _G[ "TavernFiveLobbyRow" .. i .. "Status" ]:SetText( L.STATUS_WAITING );
               _G[ "TavernFiveLobbyRow" .. i .. "Stripe" ]:SetShown( ( i % 2 ) == 0 );
               _G[ "TavernFiveLobbyRow" .. i .. "Selected" ]:SetShown( selectedHost == item.host );
               row:Show();
          else
               row.hostName = nil;
               row:Hide();
          end
     end
end

function TavernFive:SelectLobbyRow( rowIndex )
     local row = _G[ "TavernFiveLobbyRow" .. rowIndex ];
     if ( row and row.hostName ) then
          selectedHost = row.hostName;
          TavernFiveLobbyHostInput:SetText( selectedHost );
          self:RenderLobbyList();
     end
end

function TavernFive:LobbySoloClick()
     self:Cmd( "solo" );
end

function TavernFive:LobbyHostClick()
     self:Cmd( "new" );
     self:RenderLobbyList();
end

function TavernFive:LobbyJoinClick()
     local typed = strtrim( TavernFiveLobbyHostInput:GetText() or "" );
     local target = ( typed ~= "" ) and typed or selectedHost;
     if ( target and target ~= "" ) then
          self:Cmd( "join " .. target );
     end
end

function TavernFive:LobbyInviteClick()
     local target = strtrim( TavernFiveLobbyHostInput:GetText() or "" );
     if ( target and target ~= "" ) then
          self:Cmd( "invite " .. target );
          TavernFiveLobbyHostInput:SetText( "" );
     end
end
