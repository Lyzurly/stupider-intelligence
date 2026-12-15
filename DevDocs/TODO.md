- Ideas:
	- Removing a programmed arrow places a bug
		- Levelling up Program Path can allow for:
			- removing an arrow without placing a bug
			- changing an arrow's direction
	- Dialogue choices
		- Minimal if any consequences
			- Maybe getting an item or skill point
			- Mostly gives unique dialogue
	- Option to USE AI IN BATTLE
		- Doing so is a literal gamble; random chance, literal coin flip, although it may take multiple coin flips. ie, technically one of three options can occur: Success, Failure, or Keep Chatting ; Keep Chatting means that you need to flip again because the chatbot didn't get what you actually meant; failure implies it took control anyway or you accepted its incorrect response.
			- It may fail, setting back progress
				- What does setting back progress look like?
					- Randomly loading in a new maze segment?
						- Maybe it is truly randomized
						- Random segments only appear on failed chatbot uses
						- Basically maze gets harder if you fail to vibecode effectively
			- It may succeed, solving an entire section automatically
				- The downside is that the Player won't "unlock" that section
					- Oh yeah so "unlocking" is an idea too.
						- Maze segments are hidden at first; discovery is done by exploration;
						full maze reveals when complete
						- This permanently unlocks that segment so it doesn't have to be explored in the future
							- You "learned" it
							- You still have to navigate it but you can see the path forward
					- The section is only unlocked during the current battle, since a separate battle is considered "outside the context window"
			- Whether the gamble fails or succeeds, the Character who uses the chatbot will begin to Cognitively Atrophy.
				- Cognitive Atrophy can only be healed by not using the chatbot for twice as many battles as its been used for.
					- ie, a Character who used it once will need to not use it in 2 battles.
						A character who used it twice will need to not use it in 4 battles.
						A character who used it twice in two separate battles but then uses it a third time in the same battle, will need to not use it in 6 battles. 
					- The higher Cognitive Atrophy is, the higher the chance your abilities will be nerfed, and nerfed harder, making using the chatbot a potentially "better" option, until the chatbot becomes the literal only option.
					- Essentially it is a status effect that requires non-chatbot use to heal.
					- The more atrophied a teammate is, the more likely they will interrupt you outside of battle to talk about stuff they are vibecoding and why using the chatbot is good for them.

- Next:
	- Prevent pawn from ever drifting from middle?
	- Defend (why?)
	- Run (fails in boss fights)

- KNOWN BUGS:
	- Overlapped arrow on autonav start doesnt seem to consistently go in the dir?
		- Maybe the right direction often doesnt seem to happen on start?!
	- Placing overlapping arrows can cause an infinite navigation loop when 2+ arrows are constantly checked
		- Proposed fix: Don't allow overlapping arrow placement :)

- Important but only if u have time
	- Ensure programmed arrows can be changed if wrong
		- Post-stamp dialog confirmation?

- Not important and IF you have time...
	- Add in navmeshes for the rest of the segments
	- Reimplement Brute_Force_Solver and A_Star_Solver

- Definite stretch goal
	- Animate bug legs to like be crawly
	- Consider adding a helpery/componenty blackout/blackin thing to every scene that could need it and make it really comptible with holding-to-skip stuff and probably other things. Thanks Ayrton!

- Entire maybe
	- Ability like Program Path but you hold the arrows underneath the action pawn (works great with the autodetect arrow cycling) for a limited time
		- "Hot reload" (Anjack)?? "printf debugging" (anthonyewell3470)???
