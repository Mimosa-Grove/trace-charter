(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* digest - SHA-256, SHA-1, the git blob hash and the fill hash.
   Licence: AGPL-3.0-or-later. README pointer: the tests section.
   Why: the lock record's fill hash and the pin checks use these functions, so
   one module owns every digest primitive. *)

let k256 =
  [|
    0x428a2f98l;
    0x71374491l;
    0xb5c0fbcfl;
    0xe9b5dba5l;
    0x3956c25bl;
    0x59f111f1l;
    0x923f82a4l;
    0xab1c5ed5l;
    0xd807aa98l;
    0x12835b01l;
    0x243185bel;
    0x550c7dc3l;
    0x72be5d74l;
    0x80deb1fel;
    0x9bdc06a7l;
    0xc19bf174l;
    0xe49b69c1l;
    0xefbe4786l;
    0x0fc19dc6l;
    0x240ca1ccl;
    0x2de92c6fl;
    0x4a7484aal;
    0x5cb0a9dcl;
    0x76f988dal;
    0x983e5152l;
    0xa831c66dl;
    0xb00327c8l;
    0xbf597fc7l;
    0xc6e00bf3l;
    0xd5a79147l;
    0x06ca6351l;
    0x14292967l;
    0x27b70a85l;
    0x2e1b2138l;
    0x4d2c6dfcl;
    0x53380d13l;
    0x650a7354l;
    0x766a0abbl;
    0x81c2c92el;
    0x92722c85l;
    0xa2bfe8a1l;
    0xa81a664bl;
    0xc24b8b70l;
    0xc76c51a3l;
    0xd192e819l;
    0xd6990624l;
    0xf40e3585l;
    0x106aa070l;
    0x19a4c116l;
    0x1e376c08l;
    0x2748774cl;
    0x34b0bcb5l;
    0x391c0cb3l;
    0x4ed8aa4al;
    0x5b9cca4fl;
    0x682e6ff3l;
    0x748f82eel;
    0x78a5636fl;
    0x84c87814l;
    0x8cc70208l;
    0x90befffal;
    0xa4506cebl;
    0xbef9a3f7l;
    0xc67178f2l;
  |]

let rotr32 x n =
  Int32.logor (Int32.shift_right_logical x n) (Int32.shift_left x (32 - n))

let rotl32 x n =
  Int32.logor (Int32.shift_left x n) (Int32.shift_right_logical x (32 - n))

let pad (s : string) =
  let n = String.length s in
  let bit_len = Int64.mul (Int64.of_int n) 8L in
  let zeros = (56 - ((n + 1) mod 64) + 64) mod 64 in
  let out = Bytes.make (n + 1 + zeros + 8) '\000' in
  Bytes.blit_string s 0 out 0 n;
  Bytes.set out n '\x80';
  for i = 0 to 7 do
    let shift = 8 * (7 - i) in
    let byte =
      Int64.to_int
        (Int64.logand (Int64.shift_right_logical bit_len shift) 0xffL)
    in
    Bytes.set out (n + 1 + zeros + i) (Char.chr byte)
  done;
  out

let word32 b off =
  Int32.logor
    (Int32.shift_left (Int32.of_int (Char.code (Bytes.get b off))) 24)
    (Int32.logor
       (Int32.shift_left (Int32.of_int (Char.code (Bytes.get b (off + 1)))) 16)
       (Int32.logor
          (Int32.shift_left
             (Int32.of_int (Char.code (Bytes.get b (off + 2))))
             8)
          (Int32.of_int (Char.code (Bytes.get b (off + 3))))))

let hex32 h = Printf.sprintf "%08lx" h

let sha256 (input : string) =
  let msg = pad input in
  let h0 = ref 0x6a09e667l
  and h1 = ref 0xbb67ae85l
  and h2 = ref 0x3c6ef372l
  and h3 = ref 0xa54ff53al
  and h4 = ref 0x510e527fl
  and h5 = ref 0x9b05688cl
  and h6 = ref 0x1f83d9abl
  and h7 = ref 0x5be0cd19l in
  let blocks = Bytes.length msg / 64 in
  for blk = 0 to blocks - 1 do
    let base = blk * 64 in
    let w = Array.make 64 0l in
    for i = 0 to 15 do
      w.(i) <- word32 msg (base + (4 * i))
    done;
    for i = 16 to 63 do
      let x = w.(i - 15) and y = w.(i - 2) in
      let s0 =
        Int32.logxor
          (Int32.logxor (rotr32 x 7) (rotr32 x 18))
          (Int32.shift_right_logical x 3)
      in
      let s1 =
        Int32.logxor
          (Int32.logxor (rotr32 y 17) (rotr32 y 19))
          (Int32.shift_right_logical y 10)
      in
      w.(i) <- Int32.add (Int32.add (Int32.add w.(i - 16) s0) w.(i - 7)) s1
    done;
    let a = ref !h0
    and b = ref !h1
    and c = ref !h2
    and d = ref !h3
    and e = ref !h4
    and f = ref !h5
    and g = ref !h6
    and h = ref !h7 in
    for i = 0 to 63 do
      let s1 =
        Int32.logxor (Int32.logxor (rotr32 !e 6) (rotr32 !e 11)) (rotr32 !e 25)
      in
      let ch =
        Int32.logxor (Int32.logand !e !f) (Int32.logand (Int32.lognot !e) !g)
      in
      let t1 =
        Int32.add (Int32.add (Int32.add !h s1) ch) (Int32.add k256.(i) w.(i))
      in
      let s0 =
        Int32.logxor (Int32.logxor (rotr32 !a 2) (rotr32 !a 13)) (rotr32 !a 22)
      in
      let maj =
        Int32.logxor
          (Int32.logxor (Int32.logand !a !b) (Int32.logand !a !c))
          (Int32.logand !b !c)
      in
      let t2 = Int32.add s0 maj in
      h := !g;
      g := !f;
      f := !e;
      e := Int32.add !d t1;
      d := !c;
      c := !b;
      b := !a;
      a := Int32.add t1 t2
    done;
    h0 := Int32.add !h0 !a;
    h1 := Int32.add !h1 !b;
    h2 := Int32.add !h2 !c;
    h3 := Int32.add !h3 !d;
    h4 := Int32.add !h4 !e;
    h5 := Int32.add !h5 !f;
    h6 := Int32.add !h6 !g;
    h7 := Int32.add !h7 !h
  done;
  String.concat ""
    [
      hex32 !h0;
      hex32 !h1;
      hex32 !h2;
      hex32 !h3;
      hex32 !h4;
      hex32 !h5;
      hex32 !h6;
      hex32 !h7;
    ]

let sha1 (input : string) =
  let msg = pad input in
  let a = ref 0x67452301l
  and b = ref 0xefcdab89l
  and c = ref 0x98badcfel
  and d = ref 0x10325476l
  and e = ref 0xc3d2e1f0l in
  let blocks = Bytes.length msg / 64 in
  for blk = 0 to blocks - 1 do
    let base = blk * 64 in
    let w = Array.make 80 0l in
    for i = 0 to 15 do
      w.(i) <- word32 msg (base + (4 * i))
    done;
    for i = 16 to 79 do
      w.(i) <-
        rotl32
          (Int32.logxor
             (Int32.logxor w.(i - 3) w.(i - 8))
             (Int32.logxor w.(i - 14) w.(i - 16)))
          1
    done;
    let aa = ref !a
    and bb = ref !b
    and cc = ref !c
    and dd = ref !d
    and ee = ref !e in
    for i = 0 to 79 do
      let f =
        if i < 20 then
          Int32.logor (Int32.logand !bb !cc)
            (Int32.logand (Int32.lognot !bb) !dd)
        else if i < 40 then Int32.logxor (Int32.logxor !bb !cc) !dd
        else if i < 60 then
          Int32.logor
            (Int32.logor (Int32.logand !bb !cc) (Int32.logand !bb !dd))
            (Int32.logand !cc !dd)
        else Int32.logxor (Int32.logxor !bb !cc) !dd
      in
      let k =
        if i < 20 then 0x5a827999l
        else if i < 40 then 0x6ed9eba1l
        else if i < 60 then 0x8f1bbcdcl
        else 0xca62c1d6l
      in
      let temp =
        Int32.add
          (Int32.add (Int32.add (Int32.add (rotl32 !aa 5) f) !ee) k)
          w.(i)
      in
      ee := !dd;
      dd := !cc;
      cc := rotl32 !bb 30;
      bb := !aa;
      aa := temp
    done;
    a := Int32.add !a !aa;
    b := Int32.add !b !bb;
    c := Int32.add !c !cc;
    d := Int32.add !d !dd;
    e := Int32.add !e !ee
  done;
  String.concat "" [ hex32 !a; hex32 !b; hex32 !c; hex32 !d; hex32 !e ]

let git_blob_hash (input : string) =
  sha1 ("blob " ^ string_of_int (String.length input) ^ "\000" ^ input)

let is_ws c =
  c = ' ' || c = '\t' || c = '\n' || c = '\r' || c = '\011' || c = '\012'

let normalise_fill (text : string) =
  let n = String.length text in
  let out = Buffer.create n in
  let i = ref 0 in
  while !i < n && is_ws text.[!i] do
    incr i
  done;
  while !i < n do
    if is_ws text.[!i] then (
      while !i < n && is_ws text.[!i] do
        incr i
      done;
      if !i < n then Buffer.add_char out ' ')
    else (
      Buffer.add_char out text.[!i];
      incr i)
  done;
  Buffer.contents out

let fill_text value status = normalise_fill value ^ "\n" ^ status
let fill_hash value status = sha256 (fill_text value status)
