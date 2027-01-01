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

    ControlCenter { id: controlCenter }

    // Keep your existing components/Launcher.qml in this directory.
    Launcher { id: appLauncher }

    VolumeOSD { id: volumeOsd }

    Bar {
        id: bar
        audioManagerWindow: audioManager
        bluetoothManagerWindow: bluetoothManager
        networkManagerWindow: networkManager
        notificationManagerWindow: notificationManager
        controlCenterWindow: controlCenter
        launcherWindow: appLauncher
        notificationService: notifications
    }

    // One IPC target for the launcher and all four managers.
    IpcHandler {
        target: "monochrome"

        function launcher(): void {
            appLauncher.open()
        }

        function toggleLauncher(): void {
            if (appLauncher.visible && !appLauncher._isClosing)
                appLauncher.close()
            else {
                bar.closeOthers(appLauncher)
                appLauncher.open()
            }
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

        function toggleControlCenter(): void {
            bar.toggleManager(controlCenter)
        }

        function closeControlCenter(): void {
            controlCenter.close()
        }

        function closeAudio(): void {
            audioManager.close()
        }

        function closeBluetooth(): void {
            bluetoothManager.close()
        }

        function closeNetwork(): void {
            networkManager.close()
        }

        function closeNotifications(): void {
            notificationManager.close()
        }

        function closePanel(): void {
            if (appLauncher.visible && !appLauncher._isClosing)
                appLauncher.close()
            else if (audioManager.visible && !audioManager._isClosing)
                audioManager.close()
            else if (bluetoothManager.visible && !bluetoothManager._isClosing)
                bluetoothManager.close()
            else if (networkManager.visible && !networkManager._isClosing)
                networkManager.close()
            else if (notificationManager.visible && !notificationManager._isClosing)
                notificationManager.close()
            else if (controlCenter.visible && !controlCenter._isClosing)
                controlCenter.close()
        }
    }
}
