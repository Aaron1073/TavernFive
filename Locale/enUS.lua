TavernFive = TavernFive or {};
TavernFive.L = setmetatable( {}, {
     __index = function( t, k )
          return tostring( k );
     end
} );

local L = TavernFive.L;

L[ "TAVERNFIVE_LIST" ] = {
     [ 1 ] = "Aces",
     [ 2 ] = "Twos",
     [ 3 ] = "Threes",
     [ 4 ] = "Fours",
     [ 5 ] = "Fives",
     [ 6 ] = "Sixes",
     [ 7 ] = "3 of a Kind",
     [ 8 ] = "4 of a Kind",
     [ 9 ] = "Full House",
     [ 10 ] = "Small Straight",
     [ 11 ] = "Large Straight",
     [ 12 ] = "Five of a Kind",
     [ 13 ] = "Chance",
     [ 14 ] = "Upper Bonus",
     [ 15 ] = "Five of a Kind Bonus"
};

L[ "TAVERNFIVE_HINTS" ] = {
     [ 1 ] = "Count Aces",
     [ 2 ] = "Count Twos",
     [ 3 ] = "Count Threes",
     [ 4 ] = "Count Fours",
     [ 5 ] = "Count Fives",
     [ 6 ] = "Count Sixes",
     [ 7 ] = "Total Dice",
     [ 8 ] = "Total Dice",
     [ 9 ] = "Score 25",
     [ 10 ] = "Score 30",
     [ 11 ] = "Score 40",
     [ 12 ] = "Score 50",
     [ 13 ] = "Total Dice"
};

L[ "TAVERNFIVE_SUMMARY" ] = {
     UPPER_SUB = "TOTAL SCORE (Upper)",
     UPPER_BONUS = "BONUS (63+ = 35)",
     UPPER_TOTAL = "TOTAL of Upper Section",
     FIVE_KIND_BONUS = "FIVE OF A KIND BONUS (100 ea)",
     LOWER_TOTAL = "TOTAL of Lower Section",
     GRAND_TOTAL = "GRAND TOTAL"
};

L[ "TAVERNFIVE_LOBBY" ] = {
     TITLE = "Tavern Five - Game Lobby",
     AVAILABLE = "Available games",
     COL_HOST = "Host",
     COL_PLAYERS = "Players",
     COL_STATUS = "Status",
     HOST_NAME_LABEL = "Host name",
     HOST_NAME_PLACEHOLDER = "Enter character name...",
     BTN_SOLO = "Solo Game",
     BTN_HOST = "Host Game",
     BTN_JOIN = "Join Game",
     BTN_REFRESH = "Refresh",
     BTN_LOBBY = "Lobby",
     STATUS_WAITING = "Waiting",
     STATUS_PLAYING = "Playing",
     GAMES_FOUND = "%d game(s) found",
     LOBBY_FULL = "Error. That game lobby is already full (4/4).",
     ALREADY_IN_GAME = "Error. Leave your current game before joining another."
};

L[ "TAVERNFIVE_TAKENOTALLOWED" ] = "Error. Please roll first.";
L[ "TAVERNFIVE_HOLDNOTALLOWED" ] = "Error. Roll the dice before holding them.";
L[ "TAVERNFIVE_INVALID_SELECTION" ] = "Invalid selection.";
L[ "TAVERNFIVE_INVITE" ] = "%s wants to play Tavern Five. Accept (/tfive accept)?";
L[ "TAVERNFIVE_GAMEALREADYSTARTED" ] = "Error. Quit the existing game (/tfive exit) before beginning a new one.";
L[ "TAVERNFIVE_INVITESEND" ] = "Request sent. Waiting for response...";
L[ "TAVERNFIVE_INVITEDECLINE_PLAYERBUSY" ] = "Error. Player is already in another game.";
L[ "TAVERNFIVE_GAMESTARTED" ] = "Game started!";
L[ "TAVERNFIVE_PLAYERLISTBEGIN" ] = "Player list:";
L[ "TAVERNFIVE_PLAYERLISTEND" ] = "--------------";
L[ "TAVERNFIVE_PLAYERISTNOTHOST" ] = "Invite failed. Host a game before inviting other players.";
L[ "TAVERNFIVE_NORIGHTS" ] = "Only the host can do that.";
L[ "TAVERNFIVE_OWN_LIST" ] = "Score list of ";
L[ "TAVERNFIVE_YOURDICES" ] = "Dice ";
L[ "TAVERNFIVE_SEPARATION_LINE" ] = "===================";
L[ "TAVERNFIVE_JOINS_THE_GAME" ] = " joined the game.";
L[ "TAVERNFIVE_NEW_ROUND" ] = "Next round - roll your dice!";
L[ "TAVERNFIVE_ROUND_NO" ] = "Round ";
L[ "TAVERNFIVE_ENTRY_DOES_NOT_EXIST" ] = "Category does not exist!";
L[ "TAVERNFIVE_SCORE" ] = " score";
L[ "TAVERNFIVE_NO_MORE_ROLLS" ] = "No more rolls left this round.";
L[ "TAVERNFIVE_INVITE_CONFIRMED" ] = "Joined game! Waiting for host to start...";
L[ "TAVERNFIVE_BEGIN_UPPERSECTION" ] = "Upper Section";
L[ "TAVERNFIVE_SUM_UPPER" ] = "Sum upper section: ";
L[ "TAVERNFIVE_SUM_LOWER" ] = "Sum lower section: ";
L[ "TAVERNFIVE_TOTAL_SCORE" ] = "Total score: ";
L[ "TAVERNFIVE_JOKER_RULE" ] = "Wildcard rule: select the matching upper category, or an open lower category if filled.";
L[ "TAVERNFIVE_GAME_CLOSED" ] = "The host closed the game session.";

L[ "TAVERNFIVE_HELP" ] = {
     [ 1 ] = "Use /tfive or /tf <command> to interact witht he addon.",
     [ 2 ] = "/tfive - toggles the Tavern Five game board.",
     [ 3 ] = "/tfive lobby - opens the multiplayer lobby.",
     [ 4 ] = "/tfive solo - starts a solo game immediately.",
     [ 5 ] = "/tfive new - hosts a new multiplayer game.",
     [ 6 ] = "/tfive invite <player> - invites a player to your hosted game.",
     [ 7 ] = "/tfive accept - accepts a pending game invite.",
     [ 8 ] = "/tfive start - starts the game (host only).",
     [ 9 ] = "/tfive roll - rolls all unheld dice.",
     [ 10 ] = "/tfive store <1-5> - toggles holding dice 1 through 5.",
     [ 11 ] = "/tfive take <category> - scores your current roll in a category.",
     [ 12 ] = "/tfive exit - leaves or closes the current game."
};

L[ "TAVERNFIVE_HELP_RULES" ] = [[
|cffFFD100Turn Flow|r

     Roll up to 3 times per round. Click dice after Roll
     1 to hold or release them, then click any open
     scorecard row to score.

|cffFFD100Upper Section Bonus|r

     Score 63 or more across Aces through Sixes to
     earn a +35 point bonus.

|cffFFD100Lower Section|r

     3 / 4 of a Kind: Total of all 5 dice.
     Full House: 25 pts
     Small Straight: 30 pts
     Large Straight: 40 pts
     Five of a Kind: 50 pts
     Chance: Total of all 5 dice.

|cffFFD100Five of a Kind Bonus & Wildcard Rule|r

     Each extra Five of a Kind after scoring 50 adds
     +100 bonus points. You must score it in the
     matching Upper box if open, or any open Lower 
     box (Full House = 25, Straights = 30/40) if filled.
]];

L[ "TAVERNFIVE_HELP_TITLE" ] = "Tavern Five";
L[ "TAVERNFIVE_HELP_RULES_BTN" ] = "Game Rules";
L[ "TAVERNFIVE_HELP_ABOUT_BTN" ] = "About";
L[ "TAVERNFIVE_HELP_VERSION" ] = "Version %s";

L[ "TAVERNFIVE_HELP_ABOUT" ] = [[
|cffFFD100GitHub|r

     github.com/Aaron1073/TavernFive

|cffFFD100CurseForge|r

     curseforge.com/wow/addons/tavern-five

|cffFFD100License|r

     CC BY-NC-SA 4.0 International

|cffFFD100Embedded Libraries|r

     LibStub
     CallbackHandler-1.0
     LibDataBroker-1.1
     LibDBIcon-1.0
]];
