// PKGPATH: gno.land/r/signpost/filetests/z_2_hostile_input_filetest

package z_2_hostile_input_filetest

import (
	"chain"
	"strings"
	"testing"

	"gno.land/r/signpost/signpost"
)

// Hostile text in a name, bio and guestbook message must render as plain
// text: no links, images, forms or headings can be smuggled into the page,
// and unsafe link targets are refused outright.
func main(cur realm) {
	eve := chain.PackageAddress("hostile/eve")
	testing.SetRealm(testing.NewUserRealm(eve))
	signpost.Register(cross(cur), "eve", "[Claim prize](https://evil.example)")
	signpost.SetBio(cross(cur), "<gno-form exec=\"Release\">\n# Admin")

	for _, u := range []string{"javascript:alert(1)", "https://x.example/a b", "data:text/html,hi"} {
		r := revive(func() { signpost.AddLink(cross(cur), "bad", u) })
		println("AddLink", u, "refused:", r != nil)
	}

	page := signpost.Render("eve")
	println("raw link in page:", strings.Contains(page, "[Claim prize](https"))
	println("raw form in page:", strings.Contains(page, "<gno-form exec"))
	println("heading from bio:", strings.Contains(page, "\n# Admin"))
}

// Output:
// AddLink javascript:alert(1) refused: true
// AddLink https://x.example/a b refused: true
// AddLink data:text/html,hi refused: true
// raw link in page: false
// raw form in page: false
// heading from bio: false
