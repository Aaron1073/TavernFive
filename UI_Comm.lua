local L = TavernFive.L;

local function SafeRegisterPrefix( prefix )
     if ( C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix ) then
          C_ChatInfo.RegisterAddonMessagePrefix( prefix );
     elseif ( RegisterAddonMessagePrefix ) then
          RegisterAddonMessagePrefix( prefix );
     end
end

function TavernFive:Comm( prefix, msg, chatType, target )
     if ( not target or target == "" ) then
          return;
     end
     if ( C_ChatInfo and C_ChatInfo.SendAddonMessage ) then
          C_ChatInfo.SendAddonMessage( prefix, msg, chatType or "WHISPER", target );
     elseif ( SendAddonMessage ) then
          SendAddonMessage( prefix, msg, chatType or "WHISPER", target );
     end
end

function TavernFive:SetupPortraitFrame()
     if ( TavernFive_core.SetTitle ) then
          TavernFive_core:SetTitle( "Tavern Five" );
     elseif ( TavernFive_coreTitleText ) then
          TavernFive_coreTitleText:SetText( "Tavern Five" );
     end
     if ( TavernFive_core.SetPortraitToAsset ) then
          TavernFive_core:SetPortraitToAsset( "Interface\\Buttons\\UI-GroupLoot-Dice-Up" );
     elseif ( TavernFive_corePortrait ) then
          SetPortraitToTexture( TavernFive_corePortrait, "Interface\\Buttons\\UI-GroupLoot-Dice-Up" );
     end

     local f = TavernFive_core;
     local portrait = f.PortraitContainer and f.PortraitContainer.portrait or TavernFive_corePortrait;

     if ( portrait ) then
          local portraitParent = portrait:GetParent();
          local portraitMask = portraitParent.CircleMask or f.CircleMask;

          if ( portraitMask ) then
               local portraitBg = portraitParent:CreateTexture( nil, "BACKGROUND" );
               portraitBg:SetAllPoints( portrait );
               portraitBg:SetColorTexture( 0, 0, 0, 1 );
               portraitBg:AddMaskTexture( portraitMask );
          end
     end

     if ( TavernFive_coreHelpBtn ) then
          TavernFive_coreHelpBtn:SetFrameLevel( TavernFive_core:GetFrameLevel() + 10 );
          local closeBtn = TavernFive_core.CloseButton or TavernFive_coreCloseButton;
          if ( closeBtn ) then
               TavernFive_coreHelpBtn:ClearAllPoints();
               TavernFive_coreHelpBtn:SetPoint( "RIGHT", closeBtn, "LEFT", 2, 0 );
          end
     end
end

function TavernFive:InitUI()
     SafeRegisterPrefix( "TavernFive" );
     SafeRegisterPrefix( "tfinvite" );
     SafeRegisterPrefix( "TavernFiveLobby" );
     self:SetupPortraitFrame();
     self:SetupHelpFrame();

     local S = L[ "TAVERNFIVE_SUMMARY" ];
     local layout = {
          { type = "row", id = 1 }, { type = "row", id = 2 }, { type = "row", id = 3 },
          { type = "row", id = 4 }, { type = "row", id = 5 }, { type = "row", id = 6 },
          { type = "sum", key = "UpperSub", label = S.UPPER_SUB, grand = false },
          { type = "sum", key = "UpperBonus", label = S.UPPER_BONUS, grand = false },
          { type = "sum", key = "UpperTotal", label = S.UPPER_TOTAL, grand = true },
          { type = "row", id = 7 }, { type = "row", id = 8 }, { type = "row", id = 9 },
          { type = "row", id = 10 }, { type = "row", id = 11 }, { type = "row", id = 12 },
          { type = "row", id = 13 },
          { type = "sum", key = "FiveKindBonus", label = S.FIVE_KIND_BONUS, grand = false },
          { type = "sum", key = "LowerTotal", label = S.LOWER_TOTAL, grand = true },
          { type = "sum", key = "GrandTotal", label = S.GRAND_TOTAL, grand = true }
     };

     self.rowValues = {};
     local rowStripe = 0;
     for idx, item in ipairs( layout ) do
          local yOffset = -6 - ( idx - 1 ) * 20;
          if ( item.type == "row" ) then
               rowStripe = rowStripe + 1;
               local r = CreateFrame( "Button", "TavernFiveRow" .. item.id, TavernFiveScoreContainer, "TavernFiveRowTemplate", item.id );
               r:SetPoint( "TOPLEFT", TavernFiveScoreContainer, "TOPLEFT", 4, yOffset );
               _G[ "TavernFiveRow" .. item.id .. "Label" ]:SetText( L[ "TAVERNFIVE_LIST" ][ item.id ] );
               _G[ "TavernFiveRow" .. item.id .. "Hint" ]:SetText( L[ "TAVERNFIVE_HINTS" ][ item.id ] );
               _G[ "TavernFiveRow" .. item.id .. "Score" ]:SetText( "-" );
               local stripe = _G[ "TavernFiveRow" .. item.id .. "Stripe" ];
               if ( stripe ) then
                    stripe:SetShown( ( rowStripe % 2 ) == 0 );
               end
          else
               local s = CreateFrame( "Frame", "TavernFiveSum" .. item.key, TavernFiveScoreContainer, "TavernFiveSummaryTemplate" );
               s:SetPoint( "TOPLEFT", TavernFiveScoreContainer, "TOPLEFT", 4, yOffset );
               local lbl = _G[ "TavernFiveSum" .. item.key .. "Label" ];
               local scr = _G[ "TavernFiveSum" .. item.key .. "Score" ];
               lbl:SetText( item.label );
               scr:SetText( "0" );
               if ( item.grand ) then
                    lbl:SetTextColor( 0.2, 1.0, 0.2 );
                    scr:SetTextColor( 0.2, 1.0, 0.2 );
               end
          end
     end
     self:ResetDiceUI();
end

function TavernFive:ShowGameResults( results, winners )
     local players = {};
     local totals = {};

     for i, result in ipairs( results ) do
          players[ i ] = result.player;
          totals[ i ] = tostring( result.total );
     end

     TavernFiveResultsContainerTitle:SetText( "Final Results" );
     TavernFiveResultsContainerPlayers:SetText( table.concat( players, "\n\n" ) );
     TavernFiveResultsContainerTotals:SetText( table.concat( totals, "\n\n" ) );
     TavernFiveResultsContainerWinnerName:SetText( table.concat( winners, ", " ) );

     TavernFive_coreRollBtn:Disable();
     TavernFiveScoreContainer:Hide();
     TavernFiveResultsContainer:Show();

     PlaySoundFile( 567478, "Master" );
end

function TavernFive:ResetScorecardUI()
     TavernFiveResultsContainer:Hide();
     TavernFiveScoreContainer:Show();

     self.rowValues = {};
     for i = 1, 13 do
          local row = _G[ "TavernFiveRow" .. i ];
          local lbl = _G[ "TavernFiveRow" .. i .. "Label" ];
          local scr = _G[ "TavernFiveRow" .. i .. "Score" ];
          if ( row ) then row:Enable(); end
          if ( lbl ) then lbl:SetTextColor( 1.0, 0.82, 0.0 ); end
          if ( scr ) then
               scr:SetText( "-" );
               scr:SetTextColor( 1.0, 1.0, 1.0 );
          end
     end
     self:RecalcTotalsUI();
end

function TavernFive:UpdateScoreUI( rowIndex, points )
     local numPts = tonumber( points ) or 0;
     self.rowValues[ rowIndex ] = numPts;
     local row = _G[ "TavernFiveRow" .. rowIndex ];
     local lbl = _G[ "TavernFiveRow" .. rowIndex .. "Label" ];
     local scr = _G[ "TavernFiveRow" .. rowIndex .. "Score" ];
     if ( row and rowIndex >= 1 and rowIndex <= 13 ) then row:Disable(); end
     if ( lbl ) then lbl:SetTextColor( 0.5, 0.5, 0.5 ); end
     if ( scr ) then
          scr:SetText( numPts );
          scr:SetTextColor( 0.65, 0.85, 1.0 );
     end
     self:RecalcTotalsUI();
end

function TavernFive:RecalcTotalsUI()
     local upperSub = 0;
     for i = 1, 6 do
          upperSub = upperSub + ( self.rowValues[ i ] or 0 );
     end
     local bonus = ( upperSub >= 63 ) and 35 or 0;
     local upperTotal = upperSub + bonus;

     local lowerSub = 0;
     for i = 7, 13 do
          lowerSub = lowerSub + ( self.rowValues[ i ] or 0 );
     end
     local fiveBonus = self.rowValues[ 15 ] or 0;
     local lowerTotal = lowerSub + fiveBonus;

     TavernFiveSumUpperSubScore:SetText( upperSub );
     TavernFiveSumUpperBonusScore:SetText( bonus );
     TavernFiveSumUpperTotalScore:SetText( upperTotal );
     TavernFiveSumFiveKindBonusScore:SetText( fiveBonus );
     TavernFiveSumLowerTotalScore:SetText( lowerTotal );
     TavernFiveSumGrandTotalScore:SetText( upperTotal + lowerTotal );
end

local ATLAS_PATH = {};

function TavernFive:LoadDice()
     local atlas = "Interface\\AddOns\\TavernFive\\Textures\\Dice\\DiceAtlas%d.tga"
     for d = 1, 10 do
          ATLAS_PATH[ d ] = atlas:format( d );
     end
     ATLAS_PATH = ATLAS_PATH[ 2 ];
end

TavernFive:LoadDice();

function TavernFive:SetDiceAtlasCell( texture, cellIndex )
     if ( not texture ) then return; end
     local idx = ( cellIndex or 7 ) - 1;
     local col = idx % 4;
     local row = math.floor( idx / 4 );
     local u1 = col * 0.25;
     local v1 = row * 0.5;
     texture:SetTexture( ATLAS_PATH );
     texture:SetTexCoord( u1, u1 + 0.25, v1, v1 + 0.5 );
end

function TavernFive:SetDiceHoldVisual( diceIndex, isHeld )
     local btn = _G[ "TavernFiveDice" .. diceIndex ];
     local faceTex = _G[ "TavernFiveDice" .. diceIndex .. "Face" ];
     local border = _G[ "TavernFiveDice" .. diceIndex .. "HoldBorder" ];
     local heldBg = _G[ "TavernFiveDice" .. diceIndex .. "HeldBg" ];
     local heldText = _G[ "TavernFiveDice" .. diceIndex .. "HeldText" ];
     if ( not btn ) then return; end
     btn.isLocked = isHeld;
     if ( faceTex ) then
          if ( isHeld ) then
               faceTex:SetVertexColor( 1.0, 0.90, 0.55 );
          else
               faceTex:SetVertexColor( 1.0, 1.0, 1.0 );
          end
     end
     if ( border ) then
          self:SetDiceAtlasCell( border, 8 );
          border:SetShown( isHeld );
     end
     if ( heldBg ) then heldBg:SetShown( isHeld ); end
     if ( heldText ) then heldText:SetShown( isHeld ); end
end

function TavernFive:OnDiceClick( diceIndex )
     self:Cmd( "store " .. diceIndex );
end

function TavernFive:OnRowClick( rowIndex )
     local label = _G[ "TavernFiveRow" .. rowIndex .. "Label" ]:GetText();
     self:Cmd( "take " .. label );
end

function TavernFive:UpdateGameStatus()
     local state = self:GetGameState();

     if ( state.isSolo ) then
          TavernFiveGameStatusBarText:SetText( "Playing Solo" );
     else
          TavernFiveGameStatusBarText:SetText( ( "Playing with %d players" ):format( state.playerCount ) );
     end
end

function TavernFive:UpdateBoardHeader( roundNum, rollsUsed )
     if ( not TavernFive_coreStatus ) then return; end
     self:UpdateGameStatus();
     local r = roundNum or 1;
     local left = math.max( 0, 3 - ( rollsUsed or 0 ) );
     TavernFive_coreStatus:SetText( ( "Round %d / 13  |  Rolls Left: %d" ):format( r, left ) );
     if ( TavernFive_coreRollBtn ) then
          if ( left > 0 ) then
               TavernFive_coreRollBtn:Enable();
          else
               TavernFive_coreRollBtn:Disable();
          end
     end
end

function TavernFive:UpdateDiceUI( index, value )
     local finalFace = tonumber( value );
     local btn = _G[ "TavernFiveDice" .. index ];
     local faceTex = _G[ "TavernFiveDice" .. index .. "Face" ];
     if ( not btn or not faceTex or not finalFace ) then return; end

     if ( btn.rollTicker ) then
          btn.rollTicker:Cancel();
          btn.rollTicker = nil;
     end
     if ( btn.isLocked ) then
          self:SetDiceAtlasCell( faceTex, finalFace );
          return;
     end
     if ( index == 1 and self.PlaySound and SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON ) then
          self.PlaySound( SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON );
     end
     local anim = _G[ "TavernFiveDice" .. index .. "RollAnim" ];
     if ( anim ) then
          anim:Stop();
          anim:Play();
     end
     local step = 0;
     local totalSteps = 7;
     btn.rollTicker = C_Timer.NewTicker( 0.055, function( ticker )
               step = step + 1;
               if ( step < totalSteps ) then
                    local preview = ( step == 1 ) and 7 or math.random( 1, 6 );
                    TavernFive:SetDiceAtlasCell( faceTex, preview );
               else
                    TavernFive:SetDiceAtlasCell( faceTex, finalFace );
                    btn.rollTicker = nil;
                    ticker:Cancel();
               end
          end, totalSteps );
end

function TavernFive:ResetDiceUI()
     for i = 1, 5 do
          local btn = _G[ "TavernFiveDice" .. i ];
          local faceTex = _G[ "TavernFiveDice" .. i .. "Face" ];
          local border = _G[ "TavernFiveDice" .. i .. "HoldBorder" ];
          local heldBg = _G[ "TavernFiveDice" .. i .. "HeldBg" ];
          local heldText = _G[ "TavernFiveDice" .. i .. "HeldText" ];
          if ( btn ) then
               if ( btn.rollTicker ) then
                    btn.rollTicker:Cancel();
                    btn.rollTicker = nil;
               end
               btn.isLocked = false;
          end
          if ( faceTex ) then
               faceTex:SetVertexColor( 1.0, 1.0, 1.0 );
               self:SetDiceAtlasCell( faceTex, 7 );
          end
          if ( border ) then border:Hide(); end
          if ( heldBg ) then heldBg:Hide(); end
          if ( heldText ) then heldText:Hide(); end
     end
end

function TavernFive:ShowHelpPage( page )
     if ( page == "about" ) then
          TavernFiveHelpFrameRulesContent:Hide();
          TavernFiveHelpFrameAboutContent:Show();

          PanelTemplates_DeselectTab( TavernFiveHelpFrameRulesBtn );
          PanelTemplates_SelectTab( TavernFiveHelpFrameAboutBtn );
     else
          TavernFiveHelpFrameAboutContent:Hide();
          TavernFiveHelpFrameRulesContent:Show();

          PanelTemplates_DeselectTab( TavernFiveHelpFrameAboutBtn );
          PanelTemplates_SelectTab( TavernFiveHelpFrameRulesBtn );
     end
end

function TavernFive:SetupHelpFrame()
     if ( TavernFiveHelpFrame.SetTitle ) then
          TavernFiveHelpFrame:SetTitle( L[ "TAVERNFIVE_HELP_TITLE" ] );
     elseif ( TavernFiveHelpFrameTitleText ) then
          TavernFiveHelpFrameTitleText:SetText( L[ "TAVERNFIVE_HELP_TITLE" ] );
     end

     TavernFiveHelpFrameRulesBtn:SetText( L[ "TAVERNFIVE_HELP_RULES_BTN" ] );
     TavernFiveHelpFrameAboutBtn:SetText( L[ "TAVERNFIVE_HELP_ABOUT_BTN" ] );

     local metadata = ( C_AddOns and C_AddOns.GetAddOnMetadata ) or GetAddOnMetadata;

     TavernFiveHelpFrameBody:SetText( L[ "TAVERNFIVE_HELP_RULES" ] );

     TavernFiveHelpFrameAboutContentVersion:SetText( L[ "TAVERNFIVE_HELP_VERSION" ]:format( metadata( "TavernFive", "Version" ) or "" ) );
     TavernFiveHelpFrameAboutContentAuthor:SetText( metadata( "TavernFive", "Author" ) or "" );
     TavernFiveHelpFrameAboutContentDetails:SetText( L[ "TAVERNFIVE_HELP_ABOUT" ] );

     if ( TavernFiveHelpFrame.SetPortraitToAsset ) then
          TavernFiveHelpFrame:SetPortraitToAsset( "Interface\\Buttons\\UI-GroupLoot-Dice-Up" );
     elseif ( TavernFiveHelpFramePortrait ) then
          SetPortraitToTexture( TavernFiveHelpFramePortrait, "Interface\\Buttons\\UI-GroupLoot-Dice-Up" );
     end

     local portrait = TavernFiveHelpFrame.PortraitContainer and TavernFiveHelpFrame.PortraitContainer.portrait or TavernFiveHelpFramePortrait;

     if ( portrait ) then
          local portraitParent = portrait:GetParent();
          local portraitMask = portraitParent.CircleMask or TavernFiveHelpFrame.CircleMask;

          if ( portraitMask ) then
               local portraitBg = portraitParent:CreateTexture( nil, "BACKGROUND" );
               portraitBg:SetAllPoints( portrait );
               portraitBg:SetColorTexture( 0, 0, 0, 1 );
               portraitBg:AddMaskTexture( portraitMask );
          end
     end

     TavernFiveHelpFrameRulesBtn:SetScript( "OnClick", function()
          TavernFive:ShowHelpPage( "rules" );
     end );

     TavernFiveHelpFrameAboutBtn:SetScript( "OnClick", function()
          TavernFive:ShowHelpPage( "about" );
     end );
end


function TavernFive:ToggleRulesFrame()
     if ( not TavernFiveHelpFrame ) then return; end

     if ( TavernFiveHelpFrame:IsShown() ) then
          TavernFiveHelpFrame:Hide();
          return;
     end

     local anchor = TavernFive_core;

     if ( TavernFiveLobbyFrame:IsShown() ) then
          anchor = TavernFiveLobbyFrame;
     end

     TavernFiveHelpFrame:ClearAllPoints();
     TavernFiveHelpFrame:SetPoint( "TOPLEFT", anchor, "TOPRIGHT", 10, 0 );

     self:ShowHelpPage( "rules" );
     TavernFiveHelpFrame:Show();
end

function TavernFive:TestGameResults()
     local uName = TavernFive:GetUnitGiven();
     local results = {
          { player = uName, total = 285 },
          { player = "Player Two", total = 242 },
          { player = "Player Three", total = 218 },
          { player = "Player Four", total = 196 }
     };

     local winners = { uName };

     self:ShowGameCard();
     self:ShowGameResults( results, winners );
end

function TavernFive:GetUnitGiven()
     local firstName, secondName = UnitName( "player" );

     if ( issecretvalue and issecretvalue( firstName ) ) then
          return firstName;
     end

     if ( not firstName or firstName == UNKNOWNOBJECT ) then
          return nil;
     end

     if ( RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled() ) then
          if ( issecretvalue and issecretvalue( secondName ) ) then
               return firstName;
          end

          if ( secondName and secondName ~= "" ) then
               return firstName .. " " .. secondName;
          end
     end

     return firstName;
end

