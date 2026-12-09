# ZeroH Hub

PC and mobile interface with a draggable ZH toggle. Run the complete line below in a compatible executor. The Hub uses ZeroH Key Access.

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/serprah/Scripts/main/ZerohHub.luau", true))()
```

[Open the copyable loader](ZerohHub-Loader.txt) · [Raw Hub source](ZerohHub.luau)

The loader fetches the current release each time. The ZH button toggles the workspace; drag it or the window header to reposition. On small screens, use the menu button for navigation. Game tools still require the matching experience and executor capabilities.

Current shared-GUI game entries:

- [Anime Pixel Legends](Zeroh-Anime-Pixel-Legends.luau)
- [Ragdoll Soccer](Zeroh-Ragdoll-Soccer.luau)
- [Basketball Duels](Zeroh-Basketball-Duels.luau)
- [Snipe For Animals](Zeroh-Snipe-For-Animals.luau)

Each game entry opens the same updating Hub, including its themes, key screen and draggable ZH image toggle. The universal loader above is unchanged. Anime Pixel Legends includes the latest Potassium-compatible team, gear, XP and reward handling; saved resource caps and usage reservations remain in force.

RingFarm and SellLemons keep their separate existing interfaces and now have matching ZH toggles through [the shared UI adapter](ZeroHGuiLauncher.luau). Their game behavior is unchanged. These legacy adapters were compile-checked; live acceptance in those two games and physical mobile testing are still pending.


Game tools appears only after you execute the matching game script, and disappears when that controller is unloaded. A saved page does not execute a script.

Universal scripts stay listed in the Hub but open independent windows. They have their own draggable ZH toggles, minimize and unload controls, and stay open when the Hub closes or reloads. These standalone entries load only the universal application:

- [Movement Tools](Zeroh-Universal-Movement.luau)
- [Session Tools](Zeroh-Universal-Session.luau)
- [Anti-idle](Zeroh-Universal-Anti-Idle.luau)

Infinite Yield keeps its separate interface. Game-specific controls continue to use the shared Hub.
