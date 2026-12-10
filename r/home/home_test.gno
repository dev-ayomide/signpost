package home

import (
	"chain"
	"strings"
	"testing"

	"gno.land/r/signpost/signpost"
)

func TestHomeShowsOwnersCard(cur realm, t *testing.T) {
	owner = chain.PackageAddress("signpost-test/home-owner")
	if !strings.Contains(Render(""), "has no Signpost page yet") {
		t.Fatal("home without a page should say so")
	}

	testing.SetRealm(testing.NewUserRealm(owner))
	signpost.Register(cross(cur), "homey", "Homey")
	signpost.AddLink(cross(cur), "Blog", "https://example.com")

	got := Render("")
	for _, want := range []string{
		"data:image/svg+xml",                  // the card is drawn
		"$help&func=Cheer&handle=homey",       // actions are present...
		"/r/signpost/signpost$help&func=Tip", // ...and target Signpost, not this realm
		"Open @homey on Signpost",
	} {
		if !strings.Contains(got, want) {
			t.Errorf("home page is missing %q", want)
		}
	}
}
