# dbus-symbian

D-Bus for [Phorepoc OS](https://github.com/Phorepoc): the message bus that GTK and Hildon programs use to talk to each other. It is a package for the 32-bit and the 64-bit PC and is not part of any Phorepoc OS image.

| Part | Version | File |
|---|---|---|
| libdbus | 1.16.2 | `phedbus.dll` |
| dbus-glib | 0.114 | `phedbusglib.dll` |
| the session bus, dbus-daemon | 1.16.2 | `phedbusd.exe` |
| a command line client | | `phebuscall.exe` |

The upstream sources are downloaded at the versions in `recipes/pins.sh`, checked against their SHA-256, and are not copied into this repository.

## Using it

- The session bus listens on `tcp:host=127.0.0.1,port=5371`. libdbus uses this address when `DBUS_SESSION_BUS_ADDRESS` is not set, so programs find the bus without any setting. The transport is TCP on the loopback address, with ANONYMOUS authentication.
- Start the bus with `phedbusd --config-file=<drive>:\resource\dbus\session.conf --nofork --nopidfile`, after the network of the system is up.
- The bus starts a program when somebody calls a name that nobody owns. The program needs a `.service` file in `\resource\dbus\services\`, with the program in its `Exec` line.
- `phebuscall DEST PATH INTERFACE METHOD [TYPE:VALUE ...]` calls a method, as `dbus-send` does.

## Building

The build runs in a container of the [toolchain](https://github.com/Phorepoc/toolchain), `ghcr.io/phorepoc/web`. The host needs Docker and `phe` from the [pdk](https://github.com/Phorepoc/pdk). Architectures are `x32` (the 32-bit PC) and `x64` (the 64-bit PC); a build tree is for one of them.

1. Clone the repositories next to each other:

   ```sh
   for r in pdk core cxxrt glib-symbian gtk-symbian dbus-symbian; do
     git clone https://github.com/Phorepoc/$r
   done
   ```

2. Say what is built, and in which container:

   ```sh
   export PHOREPOC_IMAGE=ghcr.io/phorepoc/web PHOREPOC_ARCH=x32
   PHOREPOC_ADAPTATIONS=
   for r in cxxrt glib-symbian gtk-symbian dbus-symbian; do
     PHOREPOC_ADAPTATIONS=$PHOREPOC_ADAPTATIONS${PHOREPOC_ADAPTATIONS:+:}$PWD/$r
   done
   export PHOREPOC_ADAPTATIONS
   . dbus-symbian/package.conf
   ```

3. Get the source of the platform, and generate its headers:

   ```sh
   phe source fetch
   phe source export -a
   phe source mbg -a
   ```

4. Build the archives, then the components, then the package:

   ```sh
   phe image recipe prebuild
   phe component resources $COMPONENTS_x32
   phe component build -arch x32 $COMPONENTS_x32
   phe image recipe sis
   ```

The package is `build/sis/dbus-symbian-x32.sis`. For the 64-bit PC, use `x64` in steps 2 and 4. gtk-symbian is needed for the build only: the daemon contains its expat.

## Testing

The test programs are components as well. They write their results to the system log:

| Program | What it tests |
|---|---|
| `phedbustest` | a method call and a signal over the TCP transport and the transport inside a process |
| `phebustest` | two programs on the session bus: names, a method call, a signal, and a program that the bus starts |

## Installing and updating

Install the package of [glib-symbian](https://github.com/Phorepoc/glib-symbian) first. Then open the `.sis` file in File Manager, or install the package from the Catalogue. A newer version is installed over the old one.

## Folders

| Folder | What |
|---|---|
| `os/src/` | the DLLs, their `.def` files and the programs |
| `os/data/dbus/` | the configuration of the bus and the `.service` file of the test |
| `recipes/` | versions, download, build, package |
| `registry/` | the components for the build tools |

## Licence

Phorepoc's files are BSD-2-Clause ([LICENSE](LICENSE)). D-Bus and dbus-glib are offered under AFL-2.1 or GPL-2.0-or-later, and Phorepoc uses them under GPL-2.0-or-later. [NOTICE](NOTICE) names every part, [LICENSES](LICENSES) has the texts, and [SOURCE-OFFER.txt](SOURCE-OFFER.txt) says where the source of a package is. Every library is a DLL of its own that can be replaced.
