import QtQuick
import Quickshell
import Quickshell.Io
import "Tuple.js" as Tuple

// Signing in, in the two steps Tuple has for it: a page in the browser, then
// the code it shows. The code is taken from the clipboard, since a card under
// the bar can't be typed into.
Item {
  id: root
  visible: false

  // start | opening | code | checking
  property string step: "start"
  // "" | login | clipboard | code: what went wrong last.
  property string problem: ""
  signal signedIn()

  function start() {
    problem = ""
    step = "opening"
    login.running = true
  }
  function restart() {
    problem = ""
    step = "start"
  }
  function paste() {
    problem = ""
    clipboard.running = true
  }

  Process {
    id: login
    command: ["timeout", "20", "tuple", "login"]
    stdout: StdioCollector { id: loginOut }
    onExited: {
      const url = Tuple.loginUrl(loginOut.text)
      if (url === "") {
        root.problem = "login"
        root.step = "start"
        return
      }
      Quickshell.execDetached(["xdg-open", url])
      root.step = "code"
    }
  }

  Process {
    id: clipboard
    command: ["sh", "-c", "timeout 3 wl-paste --no-newline --type text | head -c 2000"]
    stdout: StdioCollector { id: clipboardOut }
    onExited: {
      const code = Tuple.authCode(clipboardOut.text)
      if (code === "") {
        root.problem = "clipboard"
        return
      }
      root.step = "checking"
      auth.command = ["timeout", "30", "tuple", "auth", code]
      auth.running = true
    }
  }

  // `tuple auth` exits the same way whether or not the code worked, so ask who
  // is signed in afterwards.
  Process {
    id: auth
    onExited: whoami.running = true
  }
  Process {
    id: whoami
    command: ["timeout", "10", "tuple", "whoami"]
    onExited: code => {
      if (code === 0) {
        root.step = "start"
        root.signedIn()
      } else {
        root.problem = "code"
        root.step = "code"
      }
    }
  }
}
