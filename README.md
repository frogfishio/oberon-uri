# @oberon/uri

Takes a URI apart, puts one together, and finds where a relative link leads, as RFC 3986 says. It escapes text of any kind for a path
or a query, and gives it back. The core also works in arrays of yours, without a heap.

```oberon
(* Take a URI apart, build one from texts that hold anything, and follow a link. *)
MODULE Main;
IMPORT Strings := URI.Strings, Percent := URI.Percent, Console := IO.Console, IO;

VAR parts: Strings.Parts; url, link, name: STRING; errorAt: INTEGER;

PROCEDURE main(): INTEGER;
BEGIN
  ASSERT(Strings.Split("http://tide.example:8080/north%20sea?day=1", parts, errorAt) = Strings.Ok);
  ASSERT((parts.host = "tide.example") & (parts.port = "8080") & (parts.path = "/north%20sea") & (parts.query = "day=1"));

  (* The name has a slash and the value has a question mark. Neither can end its part. *)
  ASSERT(Percent.EncodeSegment("high/low", name) = Percent.Ok);
  parts.path := "/" + name; parts.query := "note=" + Percent.EncodeValue("really? & why");
  ASSERT(Strings.Join(parts, url) = Strings.Ok);
  ASSERT(url = "http://tide.example:8080/high%2Flow?note=really%3F%20%26%20why");

  (* Where a link on that page leads. *)
  ASSERT(Strings.Resolve(url, "../charts/./today", link, errorAt) = Strings.Ok);
  ASSERT(link = "http://tide.example:8080/charts/today");
  ASSERT(Console.PrintLine(link) = IO.Ok)
RETURN 0
END main;
END Main.
```

It prints:

```text
http://tide.example:8080/charts/today
```

## Install

The commands below use a Unix shell. Gritpack shows you the [Oberon](https://oberonlang.org) compiler licence and asks you to accept it.

```sh
curl -fsSL https://get.gritpack.org/install/gritpack | sh
export PATH="$HOME/.frogfish/gritpack/bin:$PATH"
gritpack install oberon
oberon new demo
cd demo
gritpack add @oberon/uri 1.0.0
gritpack add @oberon/stdlib 1.0.0
```

Then put the program above in `src/main.ob` and run it with `oberon run`.

## Which module

| Module | For |
|---|---|
| `URI.Strings` | URIs in a `STRING`. Most programs want this one |
| `URI.Percent` | Text into one part of a URI and out of it |
| `URI` | URIs in an array of bytes, without a heap |

All of them follow the same rule: **split first, then decode; encode first, then join.** Nothing is decoded when a URI is taken apart, so
`/a%2Fb` is one segment and stays one.

## Parts

```oberon
PROCEDURE Split*(text: STRING; VAR parts: Parts; VAR errorAt: INTEGER): INTEGER;
PROCEDURE Join*(parts: Parts; VAR text: STRING): INTEGER;
```

`http://u@[::1]:80/tide?day=1#low` has these parts:

| Part | Value | Can it be missing? |
|---|---|---|
| `scheme` | `http` | Yes, then it is empty |
| `userInfo` | `u` | `hasUserInfo` tells |
| `host` | `[::1]`, with the brackets | `hasHost` tells |
| `port` | `80`, as text | `hasPort` tells |
| `path` | `/tide` | No, but it is often empty |
| `query` | `day=1` | `hasQuery` tells |
| `fragment` | `low` | `hasFragment` tells |

- Missing and empty are different: `http://a?` has an empty query, and `http://a` has none.
- A port is any row of digits, also none, as the standard has it. Whether it is a port that exists is for you to check.
- `Join` gives `Ok` only if `Split` takes the result apart into the same parts again. A host `a/b`, a query with a `#` or a port without a
  host gives `InvalidParts`, so no part can slip into another.
- To remove a part before `Join`, empty its text **and** set its `has...` to `FALSE`. To add one, also when you begin with nothing, set the text
  and set its `has...` to `TRUE`. If the two do not agree, `Join` gives `InvalidParts`. So no password stays behind unseen.
- Do not write `userInfo` to a log. It can hold a password.

## Links

```oberon
PROCEDURE Resolve*(base, relative: STRING; VAR result: STRING; VAR errorAt: INTEGER): INTEGER;
```

| Base | Reference | Result |
|---|---|---|
| `http://a/b/c/d;p?q` | `../g` | `http://a/b/g` |
| `http://a/b/c/d;p?q` | `?y` | `http://a/b/c/d;p?y` |
| `http://a/b/c/d;p?q` | `//g` | `http://g` |
| `http://a/b/c/d;p?q` | `../../../g` | `http://a/g` |
| `a:/b` | `/..//c` | `a:/.//c`, since `a://c` would name a host |

An escaped dot segment such as `%2e%2e` stays in the path. Some servers take it for `..`, so `DecodeSegment` refuses it.

The result is not brought into one form: upper and lower case, escapes and a port `:80` stay as they were written. Do not decide with `=`
whether two URIs mean the same.

### Before you send a browser there

**A link can lead to any host and any scheme, and a browser can go to another host than the one that you read here.** Browsers follow the URL
standard of WHATWG, which repairs what RFC 3986 reads by the letter:

| Link | Host by RFC 3986, and here | Host in a browser |
|---|---|---|
| `https:evil.com`, `https:/evil.com` | none | `evil.com` |
| `https:///evil.com`, `///evil.com` | there is one, and it is empty | `evil.com` |
| `http://%65vil.com/` | `%65vil.com` | `evil.com` |
| `http://2130706433/` | `2130706433` | `127.0.0.1` |

So "it has no host, so it stays on my site" is wrong. Follow a link with `http` or `https` only if the result of `Resolve` has a host, the host
is not empty, has no `%`, and is on your own list. And send the browser that result, not the link as it came:

```oberon
(* A stranger says where to go next, as in login?next=... Send a browser there only if the place is ours. *)
MODULE Main;
IMPORT Strings := URI.Strings, Text;

CONST Here = "https://tide.example/login";

(* Each host of ours, by name. A port, a user or a % in the host is never ours. *)
PROCEDURE IsOurs(parts: Strings.Parts): BOOLEAN;
RETURN (parts.scheme = "https") & parts.hasHost & (parts.host # "") & ~Text.Contains(parts.host, "%") & ~parts.hasUserInfo & ~parts.hasPort
     & (Text.EqualFoldASCII(parts.host, "tide.example") OR Text.EqualFoldASCII(parts.host, "help.tide.example"))
END IsOurs;

(* Where to send the browser: always a whole URL, never the link as it came. *)
PROCEDURE Next(link: STRING): STRING;
VAR url, result: STRING; parts: Strings.Parts; at: INTEGER;
BEGIN
  result := "https://tide.example/";
  IF Strings.Resolve(Here, link, url, at) = Strings.Ok THEN
    ASSERT(Strings.Split(url, parts, at) = Strings.Ok); IF IsOurs(parts) THEN result := url END
  END
RETURN result
END Next;

PROCEDURE IsRefused(link: STRING): BOOLEAN;
RETURN Next(link) = "https://tide.example/"
END IsRefused;

PROCEDURE main(): INTEGER;
BEGIN
  ASSERT(Next("map?day=1") = "https://tide.example/map?day=1"); ASSERT(Next("//help.tide.example/faq") = "https://help.tide.example/faq");
  ASSERT(IsRefused("https://evil.com") & IsRefused("//evil.com") & IsRefused("javascript:alert(1)") & IsRefused("https://tide.example@evil.com"));
  (* No host here, evil.com in a browser. *)
  ASSERT(IsRefused("https:evil.com") & IsRefused("https:/evil.com") & IsRefused("https:///evil.com") & IsRefused("///evil.com"));
  (* Another host in a browser: evil.com, 127.0.0.1 and evil.com. *)
  ASSERT(IsRefused("https://%65vil.com/") & IsRefused("https://2130706433/") & IsRefused("/\\evil.com"))
RETURN 0
END main;
END Main.
```

## Text in a URI

```oberon
PROCEDURE EncodeSegment*(text: STRING; VAR segment: STRING): INTEGER;
PROCEDURE EncodeValue*(text: STRING): STRING;
PROCEDURE DecodeSegment*(text: STRING; VAR segment: STRING; VAR errorAt: INTEGER): INTEGER;
PROCEDURE DecodeValue*(text: STRING; VAR result: STRING; VAR errorAt: INTEGER): INTEGER;
PROCEDURE Decode*(text: STRING; VAR result: STRING; VAR errorAt: INTEGER): INTEGER;
```

| Call | Use |
|---|---|
| `EncodeSegment` | What stands between two slashes of a path: `a/b` gives `a%2Fb`. `.` and `..` give `DotSegment`, since they mean another place |
| `EncodeValue` | The name or the value of a pair in a query: `a b&c` gives `a%20b%26c` |
| `DecodeSegment` | One segment. `DotSegment` if it is `.` or `..`, also when that was escaped |
| `DecodeValue` | The name or the value of a pair in a query. `+` is a space, as browsers write it |
| `Decode` | Any other part. `+` stays `+` |

This program reads the segments of a path and the pairs of a query, and puts a query together:

```oberon
(* The segments of a path, and the pairs of a query: split first, then decode. *)
MODULE Main;
IMPORT Strings := URI.Strings, Percent := URI.Percent, Text;

(* "/north%20sea/a%2Fb" gives "north sea|a/b|". FALSE if a segment is broken or leads elsewhere. *)
PROCEDURE Segments(path: STRING; VAR list: STRING): BOOLEAN;
VAR scan: Text.Scanner; item, segment: STRING; good: BOOLEAN; at: INTEGER;
BEGIN
  good := Text.Fields(path, "/", scan) & Text.NextField(scan, item) & (item = "");      (* nothing stands before the first slash *)
  WHILE good & Text.NextField(scan, item) DO
    good := Percent.DecodeSegment(item, segment, at) = Percent.Ok;
    list := list + (segment + "|")
  END
RETURN good
END Segments;

(* The value of the first pair with this name. FALSE if there is none, or if a pair before it is broken. *)
PROCEDURE Find(query, name: STRING; VAR value: STRING): BOOLEAN;
VAR scan: Text.Scanner; item, left, right, thisName, thisValue: STRING; good, isFound: BOOLEAN; at: INTEGER;
BEGIN
  good := Text.Fields(query, "&", scan);
  WHILE good & ~isFound & Text.NextField(scan, item) DO
    IF ~Text.Cut(item, "=", left, right) THEN left := item; right := "" END;
    good := (Percent.DecodeValue(left, thisName, at) = Percent.Ok) & (Percent.DecodeValue(right, thisValue, at) = Percent.Ok);
    isFound := good & (thisName = name); IF isFound THEN value := thisValue END
  END
RETURN isFound
END Find;

(* The brackets matter: without them each step copies all that is there already. *)
PROCEDURE Add(VAR query: STRING; name, value: STRING);
BEGIN
  IF query # "" THEN query := query + ("&" + Percent.EncodeValue(name) + "=" + Percent.EncodeValue(value))
  ELSE query := Percent.EncodeValue(name) + "=" + Percent.EncodeValue(value) END
END Add;

PROCEDURE main(): INTEGER;
VAR parts: Strings.Parts; url, list, value: STRING; at: INTEGER;
BEGIN
  parts.scheme := "https"; parts.host := "tide.example"; parts.hasHost := TRUE; parts.path := "/north%20sea/a%2Fb";
  Add(parts.query, "station", "Den Helder"); Add(parts.query, "note", "50% & more"); parts.hasQuery := TRUE;
  ASSERT(Strings.Join(parts, url) = Strings.Ok);
  ASSERT(url = "https://tide.example/north%20sea/a%2Fb?station=Den%20Helder&note=50%25%20%26%20more");

  ASSERT(Strings.Split(url, parts, at) = Strings.Ok);
  ASSERT(Segments(parts.path, list) & (list = "north sea|a/b|")); ASSERT(~Segments("/a/%2e%2e/b", list));
  ASSERT(Find(parts.query, "note", value) & (value = "50% & more")); ASSERT(~Find(parts.query, "day", value) & (value = "50% & more"))
RETURN 0
END main;
END Main.
```

Text is UTF-8 in the URI. A decoded text can hold any character, also `/` and NUL. **Do not use it as a file name without a check of your own.**

## Without a heap

`URI` works on bytes and gives places in them. This program builds with `--heap none`:

```oberon
(* The same without a heap, in arrays of the program. It says nothing if all is well. *)
MODULE Main;
IMPORT URI, Bytes;

VAR base, link: Bytes.Range; at: INTEGER;

(* The port stands at 16 to 19, and there is a query, though it is empty. *)
PROCEDURE Look(raw: ARRAY OF BYTE);
VAR r: URI.Reference; part: Bytes.Range;
BEGIN
  ASSERT(URI.Parse(raw, 0, LEN(raw), r, at) = URI.Ok);
  ASSERT(URI.Part(r, URI.Port, part) & (part.start = 16) & (part.count = 4));
  ASSERT(URI.Part(r, URI.Query, part) & (part.count = 0));
  ASSERT(~URI.Part(r, URI.Fragment, part))
END Look;

PROCEDURE Follow(page, relative, expected: ARRAY OF BYTE);
VAR dst: ARRAY 100 OF BYTE; written, i: INTEGER;
BEGIN
  base.count := LEN(page); link.count := LEN(relative);
  ASSERT(URI.Resolve(page, relative, base, link, dst, written, at) = URI.Ok); ASSERT(written = LEN(expected));
  FOR i := 0 TO written - 1 DO ASSERT(dst[i] = expected[i]) END
END Follow;

PROCEDURE main(): INTEGER;
BEGIN
  Look("https://tide.ex:8443/a%2Fb?"::bytes);
  Follow("http://a/b/c/d;p?q"::bytes, "../g"::bytes, "http://a/b/g"::bytes)
RETURN 0
END main;
END Main.
```

```oberon
PROCEDURE Parse*(raw: ARRAY OF BYTE; start, count: INTEGER; VAR value: Reference; VAR errorAt: INTEGER): INTEGER;
PROCEDURE Part*(value: Reference; kind: INTEGER; VAR part: Bytes.Range): BOOLEAN;
PROCEDURE Resolve*(base, relative: ARRAY OF BYTE; basePart, refPart: Bytes.Range;
                   VAR dst: ARRAY OF BYTE; VAR written, errorAt: INTEGER): INTEGER;
```

A `Reference` has no bytes of its own, so keep the array as it is while you use it. `Resolve` writes the whole result or nothing. An array
with room for the base, the reference and two bytes more is always large enough.

## Errors

A call that fails leaves its results as they were. `errorAt` is where the mistake is, counted from 0, or -1 if it has no place.
`Strings.Describe(status)` and `Percent.Describe(status)` give a sentence.

| Status | Meaning |
|---|---|
| Ok = 0 | It worked |
| InvalidRange | `URI` only: the range does not fit its array |
| Malformed | Not a reference of RFC 3986, or a bad escape. A space or a letter outside ASCII has to be escaped |
| NoSpace | `URI` only: the result does not fit into the array |
| InvalidBase | The base is no URI with a scheme. `errorAt` is a place in the base |
| InvalidText | The escapes are not UTF-8 |
| DotSegment | A segment `.` or `..` |
| InvalidParts | `Join`: these parts give no URI, or one that would be read with other parts, or a text and its `has...` do not agree |

## Limits

A URI may be as long as memory allows. The time grows with the length and not faster, also for a hostile text. [LIMITS.md](LIMITS.md) has the
numbers that stand in the code.

## Not supported

- RFC 3987: letters outside ASCII in a URI are refused, not escaped. Names of hosts are not turned to Punycode.
- What browsers make of an address, which is the URL standard of WHATWG. A backslash, a space or `[` in a path is an error here. Some addresses
  that are right here lead a browser to another host: see [Before you send a browser there](#before-you-send-a-browser-there).
- Zones in an IPv6 address, such as `[fe80::1%25en0]`.
- Taking a query apart into its pairs, comparing URIs, and the usual port of a scheme.

## Running the tests

```sh
git clone https://github.com/frogfishio/oberon-uri.git
cd oberon-uri
gritpack sync
oberon run --member examples
oberon run --member examples/links
oberon run --member examples/pieces
oberon run --member examples/plain
oberon run --member tests/core
oberon run --member tests/strings
oberon run --member tests/percent
oberon run --member tests/growth
```

Exit status 0 means that every test passed. A failure names the line that failed. On Linux add `--crt -l c` to the last one, which asks the
C library for the processor time.

`tests/core` has every example of RFC 3986, section 5.4. `tests/strings` makes 20,000 pairs of a base and a reference from a seed. For each it
compares `URI` and `URI.Strings`, which read a URI with code of their own, and a third version that follows the steps of
section 5.2.4 one by one.

## Licence

MIT, see [LICENSE](LICENSE).
