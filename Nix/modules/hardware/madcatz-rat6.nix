{ ... }:
{
  # Mad Catz R.A.T. 6+ (12cf:0c04) hangs after S3 resume: it stays bound to
  # usbhid but stops sending HID events until re-enumerated.
  environment.etc."systemd/system-sleep/usb-hid-resume-reset.sh" = {
    mode = "0755";
    text = ''
      #!/bin/sh
      if [ "$1" != "post" ] || [ "$2" != "suspend" ]; then
        exit 0
      fi
      for device in /sys/bus/usb/devices/*; do
        [ -e "$device/idVendor" ] || continue
        case "$(cat "$device/idVendor"):$(cat "$device/idProduct")" in
          12cf:0c04)
            echo 0 > "$device/authorized"
            sleep 0.2
            echo 1 > "$device/authorized"
            ;;
        esac
      done
    '';
  };
}
