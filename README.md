# Manic Miner, smooth version

An unofficial patch for the ZX Spectrum game Manic Miner (Software Projects release). It draws faster, without tearing, at up to double the frame rate, so movement looks smoother. The rules and pace of the game are unchanged.

**The game is not included.** You need your own copy of the tape: the Software Projects `.tzx`, 33,299 bytes.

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

- `manic-miner-smooth.ips`: only the bytes that differ
- `apply.py`: applies the patch and checks the result
- `Manic_Miner_changes.asm`: the source of the changes (sjasmplus)

## Credit

Manic Miner was written by Matthew Smith and belongs to its rights holders. This project is not connected to them or approved by them.

## Licence

The new work in this repository is under the [MIT licence](LICENSE): use it, change it and share it, including commercially, as long as you keep the notice. The licence does not cover Manic Miner itself, or the short pieces of the changes that are based on its original code. Those still belong to the game's rights holders.
