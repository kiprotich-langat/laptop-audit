# Laptop Audit

A lightweight Bash utility for collecting laptop hardware and system
diagnostics on Linux. Laptop Audit is designed to help with quick
hardware inspections, troubleshooting, and preliminary checks when
evaluating a used or refurbished laptop.

The script gathers information exposed by Linux and saves a timestamped
text report in your home directory.

## Features

-   **CPU:** processor model and CPU details using `inxi` or `lscpu`.
-   **Memory:** installed memory summary and RAM-module details where
    available.
-   **Storage:** detected drives, models, capacities, interfaces, and
    filesystem information.
-   **Drive health:** SMART information using `smartctl`, when
    `smartmontools` is installed and permissions allow it.
-   **Battery:** charge level, status, cycle count, and capacity
    information exposed by the laptop firmware.
-   **Graphics:** detected graphics adapters and kernel drivers.
-   **Network:** network-device status and wireless radio-block
    information.
-   **Thermals:** temperature readings when supported sensors and
    `lm_sensors` are available.
-   **Kernel warnings:** recent kernel warning messages, when
    accessible.

## Compatibility

Laptop Audit targets Linux systems and is particularly suited to Fedora
Workstation. The information available depends on the Linux
distribution, hardware, firmware, permissions, and installed utilities.

## Requirements

The script requires Bash and common Linux command-line utilities.

For a fuller report on Fedora, install the optional diagnostic tools:

``` bash
sudo dnf install inxi smartmontools dmidecode lm_sensors pciutils util-linux
```

Some checks use `sudo -n`, which attempts to run privileged commands
without prompting for a password. If passwordless sudo is not available,
those sections may report that elevated permissions are required. You
can run the relevant diagnostic manually with `sudo`.

## Installation

Clone the repository:

``` bash
git clone https://github.com/kiprotich-langat/laptop-audit.git
cd laptop-audit
```

Make the script executable:

``` bash
chmod +x laptop-audit.sh
```

## Usage

Run the diagnostic:

``` bash
./laptop-audit.sh
```

The script saves a timestamped report in your home directory, for
example:

``` text
~/laptop-audit-20261201-123000.txt
```

Review the report before sharing it.

### Download and run without cloning

You can also download the script directly:

``` bash
curl -fsSLO https://raw.githubusercontent.com/kiprotich-langat/laptop-audit/main/laptop-audit.sh
chmod +x laptop-audit.sh
./laptop-audit.sh
```

## Safety and privacy

-   Laptop Audit is intended to **read system and hardware information
    only**.
-   It does not format drives, change partitions, write to storage
    devices, run stress tests, or modify firmware settings.
-   Review the generated report before sharing it. Depending on the
    system and command output, it may contain hostnames, device
    identifiers, serial numbers, network details, or other information
    you may not want to publish.
-   SMART and battery readings are indicators, not guarantees of a
    drive's or battery's condition.
-   A software report cannot replace physical inspection and functional
    testing.

## Manual checks recommended

When inspecting a laptop for purchase, also test the keyboard, touchpad,
display for dead pixels or lines, hinges, USB ports, charger, webcam,
microphone, speakers, Wi-Fi, Bluetooth, and battery charging behavior.

## Limitations

Results vary by hardware and firmware. Some devices do not expose
battery cycle counts, detailed memory information, SMART data, or
temperature sensors. Missing data does not automatically mean a
component is faulty.

Laptop Audit is an information-gathering tool, not a certified
hardware-testing or repair diagnostic system. It does not independently
determine whether a laptop should be purchased.

## Contributing

Bug reports, suggestions, and improvements are welcome. When reporting
an issue, include your Linux distribution, laptop model, and relevant
command output. Remove private or identifying information before posting
logs publicly.

## License

This project is licensed under the **MIT License**. See the
[`LICENSE`](LICENSE) file for the full license text.
