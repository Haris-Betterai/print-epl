import sys
from pathlib import Path

try:
    import win32print
except ImportError:
    print("ERROR: pywin32 is not installed.")
    print("Run: pip install pywin32")
    sys.exit(1)


def find_zebra_printer():
    """Find a Zebra/ZD220 printer installed in Windows."""
    flags = (
        win32print.PRINTER_ENUM_LOCAL
        | win32print.PRINTER_ENUM_CONNECTIONS
    )

    printers = win32print.EnumPrinters(flags)

    for printer in printers:
        name = printer[2]
        if "ZD220" in name.upper():
            return name

    for printer in printers:
        name = printer[2]
        if "ZEBRA" in name.upper():
            return name

    return None


def print_epl(file_path):
    """Send an EPL file directly to the printer as RAW data."""

    file_path = Path(file_path)

    if not file_path.exists():
        print(f"ERROR: File not found: {file_path}")
        return False

    if not file_path.is_file():
        print(f"ERROR: Not a file: {file_path}")
        return False

    if file_path.suffix.lower() != ".epl":
        print("ERROR: The file must have a .epl extension.")
        return False

    printer_name = find_zebra_printer()

    if not printer_name:
        print("ERROR: Zebra ZD220 printer was not found.")
        print()
        print("Installed printers:")

        flags = (
            win32print.PRINTER_ENUM_LOCAL
            | win32print.PRINTER_ENUM_CONNECTIONS
        )

        for printer in win32print.EnumPrinters(flags):
            print(f"  {printer[2]}")

        return False

    print(f"Printer : {printer_name}")
    print(f"File    : {file_path}")
    print()

    data = file_path.read_bytes()

    if len(data) == 0:
        print("ERROR: File is empty.")
        return False

    printer_handle = None

    try:
        printer_handle = win32print.OpenPrinter(printer_name)

        job_info = (file_path.name, None, "RAW")
        job_id = win32print.StartDocPrinter(printer_handle, 1, job_info)

        try:
            win32print.StartPagePrinter(printer_handle)
            try:
                win32print.WritePrinter(printer_handle, data)
            finally:
                win32print.EndPagePrinter(printer_handle)
        finally:
            win32print.EndDocPrinter(printer_handle)

        print(f"Print job sent successfully. Job ID: {job_id}")
        return True

    except Exception as e:
        print(f"ERROR: Failed to print.\n\n{e}")
        return False

    finally:
        if printer_handle:
            win32print.ClosePrinter(printer_handle)


def main():
    if len(sys.argv) != 2:
        print("EPL Printer - Send EPL files to Zebra printers")
        print()
        print("Usage:")
        print("  print_epl.exe <file.epl>")
        print()
        print("Example:")
        print("  print_epl.exe label.epl")
        return 1

    return 0 if print_epl(sys.argv[1]) else 1


if __name__ == "__main__":
    sys.exit(main())
