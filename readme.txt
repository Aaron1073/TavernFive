Yahtzee is a dice game which is played whith five dice. You have to make different cominations by rolling them and deciding which one you want to keep and which one you want to reroll.
It is possible to roll the dice up to three times.
There are 13 different combinations which can be used once.
After 13 rounds the game ends.
Of course it has multiplayer support.
Player do not really interact witch each other like in games like chess.
	
Nevertheless, tactical planning is important.
If your opponents have lots of points more than you, it may be a good idea to play with a higher risk and if it seems that you already won the game, you should not waste points by trying to reach unrealistic goals.


The rules of Yahtzee can be found at:
http://en.wikipedia.org/wiki/Yahtzee#Rules_overview


At the moment, there is no GUI.
Is anyone interested in creating one?
All functions can be reached through slash commands.
Type /yah help to get a list of available commands.

Multiplayer:
There is no limit of players that can play at the same time in the same game.
In every game there is always one host (the one who created the game). Only this player is able to invite other.
The host performs most of the actions; other player only send commands and receive messages to/from the host.

To create a game, type:
/yah new
Invite as much player you want, of corse they have to own this addon, too.
/yah invite <player> (without <>)
Start the game
/yah start

When finished, type:
/yah exit


The current version should be free of major bugs, but there are still possibilities to create error messages if you do senseless things like rolling before a game has started.

Please report any bugs and conflicts with other addons.
It will be helpful if you announce the line in which the (lua-)error has occured.

Update:

The exact names of the possible combinations are required for the /yah take command.
They can be looked up by the /yah ls command or in the localization file.
WARNING: Do not chance these names because otherwise the multiplayer will not work correctly.

"only aces"

"only twos"

"only threes"

"only fours"

"only fives"

"only sixes"

"3 of a kind"

"4 of a kind"

"full house"

"small straight"

"large straight"

"yahtzee"

"chance"


Note: "yahtzee bonus is not implemented yet.
