Capacity Limit Bypass (CLB) fix for Project Zomboid 42.23.0

This is an unofficial workaround. CLB is made by dane. This only changes CLB's version check.
Tested only on 42.23.0 (build bda9fe80f6), with CLB loaded through -javaagent.

What went wrong
After the 42.23.0 update the main menu no longer shows "CLB: Loaded" and bags are capped at 50 again.

Why
CLB checks the game's code when it starts. 42.23.0 changed one method: GameServer.receivePlayerConnect now returns boolean instead of void. CLB's check sees the change and refuses to patch anything.

The fix
Two class files inside CapacityLimitBypass.jar contain the text "...Ljava/lang/String;)V". Changing the last letter to Z makes the check pass. The text stays the same length. Nothing else in the jar is touched.

Read the script first
Patch-CLB-42.23.ps1 is short. Open it in Notepad and read it before you run it. It opens only the jar you point it at, changes those two files, and makes a backup next to it. It downloads nothing and touches nothing else. Never run a script you have not read.

Steps
1. Close the game.
2. Download Patch-CLB-42.23.ps1 and open it in Notepad. If your game is not on D:\Program Files (x86)\Steam, change the $jar path on the first line to where your CapacityLimitBypass.jar is.
3. Open PowerShell, paste the whole script, press Enter.
4. You should see "Backup saved as ...", then "Patched.", then these two lines (the long codes must match exactly):

   clb/impl/PatchValidator.class  DE9C281457CC5CEC8504E0BEA34773E336D55067762B3EDAA654AC4D4E261CB8
   clb/impl/CapacityTransformer$GameServerVisitor.class  52741E50D00AE77C35C0F5CB0DE75FAE76C81D7A6F5780D76D56E05E9685FD6C

   If you see "STOP" instead, nothing was changed. Your jar is probably a different version or already patched.
5. Start the game. The bottom of the main menu should say "CLB: Loaded" in green. That is how you know it worked.

Want to try it safely first?
Copy CapacityLimitBypass.jar to a file called test.jar somewhere else, set $jar in the script to that test.jar, and run it. If you see the two lines from step 4, the script works on your jar. Your real jar is not touched. Delete test.jar and test.jar.orig afterwards.

How to undo
Close the game. In the game folder, the backup is CapacityLimitBypass.jar.orig. Copy it over CapacityLimitBypass.jar:

   Copy-Item 'D:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid\CapacityLimitBypass.jar.orig' 'D:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid\CapacityLimitBypass.jar' -Force

(Change the path if your game is somewhere else.)

When dane releases an official update
This fix is only a stopgap. Once dane updates CLB for 42.23.0, switch to his version and stop using this one.

How to tell he updated it
Steam downloads mod updates by itself, but only into its own folder, not into your game folder. Look at this file (change the drive if yours is different):

   D:\Program Files (x86)\Steam\steamapps\workshop\content\108600\2719850086\mods\Capacity Limit Bypass\42.0\CapacityLimitBypass.jar

The old version is 167,558 bytes. If the size is different, or the date is new, he has updated it.

How to switch to his version
1. Close the game.
2. Keep a copy of your fixed jar, in case his version does not work yet:

   Copy-Item 'D:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid\CapacityLimitBypass.jar' 'D:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid\CapacityLimitBypass.jar.patched'

3. Copy his new jar over the one in your game folder:

   Copy-Item 'D:\Program Files (x86)\Steam\steamapps\workshop\content\108600\2719850086\mods\Capacity Limit Bypass\42.0\CapacityLimitBypass.jar' 'D:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid\CapacityLimitBypass.jar' -Force

   (You can also do this in File Explorer: copy the file from the first folder and paste it into the game folder, then choose Replace.)
4. Start the game. "CLB: Loaded" in green on the main menu means his version works. You are done. Do not run the fix script again.
5. If it does not say "CLB: Loaded", his version may not support your game version yet. Close the game and put the fixed jar back:

   Copy-Item 'D:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid\CapacityLimitBypass.jar.patched' 'D:\Program Files (x86)\Steam\steamapps\common\ProjectZomboid\CapacityLimitBypass.jar' -Force

Cleaning up
Once his version works, you can delete CapacityLimitBypass.jar.orig and CapacityLimitBypass.jar.patched from the game folder.

If you run the fix script on a jar that is already fixed or already updated, it prints "STOP" and changes nothing.

If the game updates again
CLB may break again. This fix is only for the 42.23.0 change.

