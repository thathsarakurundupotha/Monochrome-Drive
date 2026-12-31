import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "components"
import "services"
import qs.Colors 1.0

ShellRoot {
    id: root


    NotificationService {
        id: notifications
    }

    AudioManager { id: audioManager }
    BluetoothManager { id: bluetoothManager }
    NetworkManager { id: networkManager }

    NotificationManager {
        id: notificationManager
        service: notifications
    }

    NotificationPopups {
        id: notificationPopups
        service: notifications
    }

    // Keep your existing components/Launcher.qml in this directory.
    Launcher { id: appLauncher }

    VolumeOSD { id: volumeOsd }

    Bar {
        id: bar
        audioManagerWindow: audioManager
        bluetoothManagerWindow: bluetoothManager
        networkManagerWindow: networkManager
        notificationManagerWindow: notificationManager
        notificationService: notifications
    }

    // One IPC target for the launcher and all four managers.
    IpcHandler {
        target: "monochrome"

        function launcher(): void {
            appLauncher.open()
        }

        function toggleLauncher(): void {
            if (appLauncher.visible)
                appLauncher.close()
            else
                appLauncher.open()
        }

        function closeLauncher(): void {
            appLauncher.close()
        }

       function toggleAudio(): void {
        bar.toggleManager(audioManager)
      }

      function toggleBluetooth(): void {
          bar.toggleManager(bluetoothManager)
      }

      function toggleNetwork(): void {
          bar.toggleManager(networkManager)
      }

function toggleNotifications(): void {
            bar.toggleManager(notificationManager)
        }
    }
}
