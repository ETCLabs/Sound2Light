# Console setup

- [Choosing a protocol](#choosing-a-protocol)
- [Eos family](#eos-family)
- [Cobalt](#cobalt)
- [ColorSource](#colorsource)
- [Hog 4](#hog-4)
- [Other OSC receivers](#other-osc-receivers)
- [Checking the connection](#checking-the-connection)

Both devices must be on the same network with compatible IP addresses. The console menu names below for Cobalt and ColorSource come from the original project manual (2017) and may differ in your console software.

## Choosing a protocol

| Console | Protocol in Sound2Light | Ports |
|---|---|---|
| Eos family | TCP 1.0 (recommended) | 3032 |
| Eos family, UDP | UDP | Tx 8001, Rx 8000 |
| Cobalt | UDP | Tx 8001, Rx 8000 |
| ColorSource | UDP | Tx 8001, Rx 8000 |
| Hog 4 | Match the console | Match the console |

With UDP the ports cross over: the port Sound2Light transmits to is the port the console receives on.

With TCP, Sound2Light is the client. It connects to the console, and one connection carries both directions.

## Eos family

The original manual asks for Eos or Eos Nomad 2.3.3 or later.

### TCP (recommended)

Eos listens for OSC over TCP on port 3032 ([ETC support article](https://support.etcconnect.com/ETC/Consoles/Eos_Family/Software_and_Programming/TCP_port_for_OSC_communication_with_Eos_Software)).

1. Enable **OSC RX** and **OSC TX** in *Setup > System > Show Control > OSC*. In older versions these are called *String RX* and *String TX*, or *String and OSC Tx*.
2. Check the **OSC TCP mode**:

   | Eos version | Location |
   |---|---|
   | 3.2.0 and later | *Setup > System > Show Control > OSC* |
   | Before 3.2.0 | Eos shell, *Settings > Network > Interface Protocols* |

3. In Sound2Light set:

   | Setting | Value |
   |---|---|
   | OSC IP Address | The console's address |
   | OSC Protocol | `TCP 1.0` if Eos uses OSC 1.0 (packet length, its default), `TCP 1.1` if it uses OSC 1.1 (SLIP) |
   | OSC TCP Port | `3032` |
   | Console Type | `Eos` |

Newer Eos versions also offer a "Third Party OSC" connection on port 3037, which uses OSC 1.1. Sound2Light was written before that existed and has not been tested with it. If you try it, choose `TCP 1.1` and port `3037`.

### UDP

1. Enable OSC RX and TX as above. In older versions, also enable *UDP Strings & OSC* in the shell's network settings.
2. In Eos set the OSC UDP **RX** port to `8001`, the **TX** port to `8000`, and the TX IP address to the Sound2Light computer.
3. In Sound2Light choose `UDP`, Tx `8001`, Rx `8000`.

### Notes

- Sound2Light sends as Eos user 0, the background user, so its messages stay off your command line.
- Tempo control needs the console language set to English.
- `Sound2Light_Magic_Sheet_Example.esf` contains a Magic Sheet for controlling Sound2Light from Eos.

## Cobalt

1. Open *Browser > General Settings > Play Settings*.
2. Tick **Active** in the OSC section.
3. Set the input port to `8001`, the output port to `8000`, and the output IP to the Sound2Light computer.
4. In Sound2Light choose `UDP` and the console type that matches your software: `Cobalt 7.2` or `Cobalt 7.3+`. The two use different messages.

## ColorSource

1. Open *Setup > Settings > Console*.
2. Set the OSC remote control IP to the Sound2Light computer.
3. Set the send port to `8000` and the receive port to `8001`.
4. In Sound2Light choose `UDP` and console type `ColorSource`.

Tempo control is not available for ColorSource.

## Hog 4

Hog 4 templates were added in version 0.0.3.1.0.1. The original project does not document the console-side settings.

1. Enable OSC input on the console and note its protocol and port. See the Hog 4 documentation.
2. Enter the same protocol and port in Sound2Light, and the console's IP address.
3. Choose console type `Hog 4`.

Fader values run from 0 to 255 in the current source. Version 0.0.3.1.0.2 and earlier limit them to 100, so faders stop short of full. Tempo control is not available for Hog 4.

## Other OSC receivers

Any device or program that accepts OSC can be used. Set its address, protocol and port, then assign **Custom** messages. See [Message syntax](osc-reference.md#message-syntax).

## Checking the connection

1. **TCP:** the send dot above the spectrum should not be red.
2. Open **OSC Monitor** and tick both boxes.
3. Assign a message to any trigger and hold **Test**. An `[Out]` line should appear and the console should react.
4. To check the other direction, send `/s2l/enabled=1` from the console. An `[In]` line should appear.

If something does not work, see [Troubleshooting](troubleshooting.md).
