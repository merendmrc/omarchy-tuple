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
    verify(!Tuple.isRoomUrl("https://tuple.app.evil.test/c/abc123"))
    compare(Tuple.avatarUrl({ avatar_url: "http://example.com/a.png" }), "")
    compare(Tuple.avatarUrl(null), "")
  }

  function test_names() {
    compare(Tuple.initials("Ada King Lovelace"), "AL")
    compare(Tuple.initials(""), "?")
    compare(Tuple.shortName({ full_name: "Grace Hopper" }), "Grace")
    compare(Tuple.personName({ full_name: "x".repeat(60) }).length, 40)
  }

  function test_findOtherPerson() {
    const me = { id: 1, email: "me@example.com", full_name: "Me" }
    const ada = { id: 2, email: "ada@example.com", full_name: "Ada" }
    compare(Tuple.findOtherPerson({ callee: me, caller: ada }, 1, me.email).id, 2)
    compare(Tuple.findOtherPerson({ callee: me }, 1, me.email), null)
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
}
