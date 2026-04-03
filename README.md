# Quake1-ShrinkGun

## What it does:
Changes the nailguns to act as a shrink gun. Shooting an ememy reduces its size by 10% until it's 50% of its original size, at which point running into it "squashes" it (killing it)

Demo: [https://imgur.com/a/Qw5JrYz](https://imgur.com/a/Qw5JrYz)

## How to use it:
Make a "shrinkgun" directory in your Quake1 directory, put the "PROGS.DAT" file in the directory, and launch the game with:
```
quake.exe -game shrinkgun
```

Then shoot enemies with the nailgun five times, and walk into them.

## How to compile it
* download QuakeC Compiler (QCC) from [https://github.com/id-Software/Quake-Tools/tree/master/qcc](https://github.com/id-Software/Quake-Tools/tree/master/qcc)
* download this repo's "src" directory
* run DOSBox, mount both paths, and in the "src" directory and run:
```
<path_to_qcc>\qccdos.exe
```
(or use a [more modern qcc compiler binary](https://github.com/hypn/quake-qcc-binaries) like `qcc-i686-linux-gnu`)

## Known Issues / TODOs:
* several enemies can't be shrunk _yet_ (Enforce, Death Knight, Rotfish, Spawn, Vore, Chthon and Shub-Niggurath) - I didn't get around to shrinking their models, mapping their "death" (squash) animations, etc
* shrunk enemies still have full sized gibs and heads when they explode - should just be a matter of shrinking the `.mdl` files and checking their shrink size value to determine which to use
* some clipping issues (eg: Scrags)
* squashed enemies might not always be facing the right way
* enemy shadows in "Quake Enhanced" will likely still be full sized
