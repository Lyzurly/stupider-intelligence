- Next:
	- Arrows lock to center
		- Prevent pawn from ever drifting from middle?
	- Cancellable abilities (ie forfeit remaining limit)
	- Defend (why?)
	- Run (fails in boss fights)

- KNOWN BUGS:
	- Overlapped arrow on autonav start doesnt seem to consistently go in the dir?
		- Maybe the right direction often doesnt seem to happen on start?!
	- Placing overlapping arrows can cause an infinite navigation loop when 2+ arrows are constantly checked
		- Proposed fix: Don't allow overlapping arrow placement :)
			- This probably requires you get the centered arrow placement thing working too 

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
