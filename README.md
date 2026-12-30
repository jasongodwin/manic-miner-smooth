# Manic Miner, smooth version

An unofficial patch for the ZX Spectrum game Manic Miner (Software Projects release). It draws faster, without tearing, at up to double the frame rate, so movement looks smoother. The rules of the game are unchanged. It runs slightly faster than the original, by about 12% in our test.

There is also a **flat out** version, which runs as fast as the Spectrum can manage.

## The two versions

| | Original | Smooth | Flat out |
|---|---|---|---|
| File | not included | `Manic_Miner_smooth.tzx` | `Manic_Miner_flat_out.tzx` |
| Speed of the game | normal | about 1.1 times | about 4 times |
| Turns of the game per second | about 11 | 12.5 | about 44 |
| Time to finish Central Cavern with the same moves | 50 seconds | 45 seconds | 13 seconds |
| Extra half-way picture between turns | no | yes | no |
| Tune while you play | yes | yes | no |

- **Smooth** is the one to play. It waits for the TV picture, so the pace stays steady and the drawing doesn't tear.
- **Flat out** is for fun, or to see how fast the new drawing is. It never waits, so everything moves about four times as fast, the speed varies with what is on screen, and the picture can tear. The tune is silent because it is played during the waiting time. The rules are the same.

The figures come from playing the same key presses through each tape in a small 48K Spectrum emulator, in Central Cavern only. Other caverns, emulators and real machines may differ a little.

## Play it

1. Click `Manic_Miner_smooth.tzx` or `Manic_Miner_flat_out.tzx` in the list of files above, then click the download button (**Download raw file**).
2. Open the file in a ZX Spectrum emulator that opens `.tzx` files, such as [Fuse](https://fuse-emulator.sourceforge.net/), set to a 48K Spectrum at normal speed.
3. If it doesn't start by itself, type `LOAD ""`, press Enter and play the tape. On a 48K Spectrum, `J` types `LOAD`.

Both files are complete tapes, so you don't need the patch below to play them.

# Patch your own tape instead

If you already have the original tape, you can make the smooth version yourself. The result is identical to `Manic_Miner_smooth.tzx`. There is no patch file for flat out.

## What you need

- Your own copy of the tape: Manic Miner, Software Projects release, as a `.tzx` file of 33,299 bytes. Other releases won't work.
- Python 3, which is free from [python.org](https://www.python.org/downloads/).
- A ZX Spectrum emulator that opens `.tzx` files, such as [Fuse](https://fuse-emulator.sourceforge.net/).

## Step by step

1. On this page, click the green **Code** button, then **Download ZIP**. Unzip it.
2. Copy your tape into the unzipped folder and rename it `original.tzx`.
3. Open a command window in that folder.
   - **Mac:** open Terminal, type `cd` and a space, drag the folder onto the window and press Enter.
   - **Windows:** open the folder, click the address bar, type `cmd` and press Enter.
4. Type this and press Enter:

   **Mac or Linux**

       python3 apply.py original.tzx smooth.tzx

   **Windows**

       py apply.py original.tzx smooth.tzx

5. When it says `Done: smooth.tzx`, the new tape is in the same folder. Your original is not changed.
6. Open `smooth.tzx` in your emulator, set to a 48K Spectrum. If it doesn't start by itself, type `LOAD ""`, press Enter and play the tape. On a 48K Spectrum, `J` types `LOAD`.

## If something goes wrong

| Message | What to do |
|---|---|
| `This is not the tape the patch was made for` | Your tape is a different release, or has already been patched. Use an unchanged Software Projects `.tzx` of 33,299 bytes. |
| `That output file already exists` | Choose another name, such as `smooth2.tzx`, or move the old file. |
| `No such file or directory` | Check that the tape is in the same folder and is called `original.tzx`. Windows may hide the `.tzx` ending. |
| `python3: command not found`, or `py` is not recognised | Install Python 3, then open a new command window. |

You can also apply `manic-miner-smooth.ips` with any IPS patching tool, but it won't check that you have the right tape.

## Files

- `Manic_Miner_smooth.tzx`: the complete game, smooth version
- `Manic_Miner_flat_out.tzx`: the complete game, flat out version
- `manic-miner-smooth.ips`: only the bytes that differ
- `apply.py`: applies the patch and checks the result
- `Manic_Miner_changes.asm`: the source of the smooth version's changes (sjasmplus)

Flat out is the smooth version with two bytes of the code changed, plus the tape's checksum:

| Address | Smooth | Flat out | Effect |
|---|---|---|---|
| 39252 | 2 | 0 | never draws the half-way picture |
| 39332 | 103 | 201 (`RET`) | never waits for the TV picture, or plays the tune |

## Credit

Manic Miner was written by Matthew Smith and belongs to its rights holders. This project is not connected to them or approved by them.

## Licence

The new work in this repository is under the [MIT licence](LICENSE): use it, change it and share it, including commercially, as long as you keep the notice. The licence does not cover Manic Miner itself, including the game inside the two `.tzx` files, or the short pieces of the changes that are based on its original code. Those still belong to the game's rights holders.
