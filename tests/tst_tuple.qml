import QtQuick
import QtTest
import "../Tuple.js" as Tuple

// Run with: /usr/lib/qt6/bin/qmltestrunner -input tests
TestCase {
  name: "Tuple"

  function test_emails() {
    verify(Tuple.isEmail("ada@example.com"))
    verify(!Tuple.isEmail("--raw@example.com"))
    verify(!Tuple.isEmail("a$(id)@x y"))
    verify(!Tuple.isEmail(null))
  }

  function test_ids_and_urls() {
    verify(Tuple.isSafeId("abc_1-2"))
    verify(!Tuple.isSafeId("--call"))
    verify(Tuple.isRoomUrl("https://tuple.app/c/abc123"))
    verify(Tuple.isRoomUrl("https://tuple.app/c/acme/design-team"))
    verify(!Tuple.isRoomUrl("https://tuple.app.evil.test/c/abc123"))
    verify(!Tuple.isRoomUrl("https://tuple.app/c/../login"))
    verify(!Tuple.isRoomUrl("https://tuple.app/c/a/b/c"))
    verify(!Tuple.isRoomUrl("https://tuple.app/c/a b"))
    const avatar = u => Tuple.avatarUrl({ avatar_url: u })
    for (const u of ["https://abc123.cloudfront.net/AbCd1234", "https://example.com/avatar/1f?s=80&d=404"])
      compare(avatar(u), u)
    for (const u of ["http://example.com/a.png", "https://192.168.1.1/a", "https://localhost/a",
                     "https://example.com:8080/a", "https://me@example.com/a", "file:///etc/passwd"])
      compare(avatar(u), "")
    compare(Tuple.avatarUrl(null), "")
  }

  function test_names() {
    compare(Tuple.initials("Ada King Lovelace"), "AL")
    compare(Tuple.initials(""), "?")
    compare(Tuple.shortName({ full_name: "Grace Hopper" }), "Grace")
    compare(Tuple.personName({ full_name: "x".repeat(60) }).length, 40)
  }

  function test_hue() {
    compare(Tuple.hue("Ada Lovelace"), Tuple.hue("Ada Lovelace"))
    verify(Tuple.hue("Ada Lovelace") !== Tuple.hue("Grace Hopper"))
    for (const name of ["Ümit Şahin 🦀", "", null, "x".repeat(500)])
      verify(Tuple.hue(name) >= 0 && Tuple.hue(name) < 1)
  }

  function test_findOtherPerson() {
    const me = { id: 1, email: "me@example.com", full_name: "Me" }
    const ada = { id: 2, email: "ada@example.com", full_name: "Ada" }
    compare(Tuple.findOtherPerson({ callee: me, caller: ada }, 1, me.email).id, 2)
    compare(Tuple.findOtherPerson({ callee: me }, 1, me.email), null)
  }

  function test_invites() {
    compare(Tuple.inviteCallId({ id: 7, call_id: "abc-1" }), "abc-1")
    compare(Tuple.inviteCallId({ call: { id: "c2" } }), "c2")
    compare(Tuple.inviteCallId({ id: 7 }), "")
    compare(Tuple.inviteCallId({ call_id: "--help" }), "")
    compare(Tuple.callInvites([{ call_id: "a" }, { invitee_email: "x@example.com" }, null]).length, 1)
    compare(Tuple.callInvites(undefined), [])
  }

  function test_contactList() {
    const list = Tuple.contactList([
      { email: "z@example.com", full_name: "Zed", status: "offline" },
      { email: "b@example.com", full_name: "<b>Bo</b>", status: "busy" },
      { email: "a@example.com", full_name: "Al", status: "online" },
      { email: "bot@example.com", full_name: "Bot", status: "online", is_agent: true },
      { email: "broken", full_name: "Broken" }
    ])
    compare(list.map(c => c.name), ["Al", "<b>Bo</b>", "Zed"])
    compare(Tuple.contactList(undefined), [])
  }

  function test_mergeContacts() {
    const merged = Tuple.mergeContacts([{ id: 1, status: "online" }, { id: 2 }], {
      contacts_removed: [2], contacts_added: [{ id: 3 }], contacts_changed: [{ id: 1, status: "busy" }]
    })
    compare(merged.map(c => c.id), [1, 3])
    compare(merged[0].status, "busy")
  }

  function test_duration() {
    compare(Tuple.duration(65000), "1:05")
    compare(Tuple.duration(3661000), "1:01:01")
    compare(Tuple.duration(-5), "0:00")
  }

  function test_versions() {
    verify(Tuple.isNewer("v2026_12_29.0", "v2026_12_21.0"))
    verify(Tuple.isNewer("v2027_01_02.0", "v2026_12_29.3"))
    verify(Tuple.isNewer("v2026_12_21.10", "v2026_12_21.9"))
    verify(!Tuple.isNewer("v2026_12_21.0", "v2026_12_21.0"))
    verify(!Tuple.isNewer("v2026_12_20.9", "v2026_12_21.0"))
    for (const bad of ["", null, "2026", "v2026_12_29.0; rm -rf", "<b>v2026_12_29.0</b>"])
      verify(!Tuple.isNewer(bad, "v2026_12_21.0"))
    compare(Tuple.releaseVersion('{"version":"v2026_12_29.0","url":"x"}'), "v2026_12_29.0")
    for (const bad of ["", "<html>", "null", '{"version":"latest"}', '{"version":7}'])
      compare(Tuple.releaseVersion(bad), "")
    compare(Tuple.versionDate("v2026_12_29.0").getDate(), 29)
    compare(Tuple.versionDate("nope"), null)
  }

  function test_signIn() {
    const page = "https://production.tuple.app/start?code_challenge=3a_B-9&os=linux"
    compare(Tuple.loginUrl("Tuple Login Instructions:\n\n    " + page + "\n\nAfter logging in"), page)
    compare(Tuple.loginUrl("https://production.tuple.app.evil.test/start?a=b"), "")
    compare(Tuple.loginUrl("already logged in"), "")
    compare(Tuple.authCode("  Ab12_c-9.x \n"), "Ab12_c-9.x")
    for (const bad of ["", "--help", "short", "two words", "https://example.com/abc", "a".repeat(601), "abc;$(id)"])
      compare(Tuple.authCode(bad), "")
    verify(Tuple.isInviteUrl("https://production.tuple.app/onboarding/team_invitations/a1B2-c3"))
    verify(!Tuple.isInviteUrl("https://example.com/onboarding/team_invitations/a1"))
    verify(!Tuple.isInviteUrl("https://production.tuple.app/onboarding/x?next=//evil.test"))
  }

  function test_settingValues() {
    const v = Tuple.settingValues("overlay | 1 | Show \"overlay\" (0|1)\ncapture | auto | How (auto|x11|portal)\nwebcam |  | Last picked\nerror: x\n")
    compare(v, { overlay: "1", capture: "auto", webcam: "" })
    compare(Tuple.settingValues(null), {})
  }
}
