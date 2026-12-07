// THE CARRIAGE - 100 passengers in one scrolling train carriage
//
// LEFT / RIGHT = move along the carriage     UP / DOWN = jump 10 passengers
// keys 1-5 (or click the buttons) = turn a layer on / off      0 = all on

String DATA_FILE = "passengers.csv";
int BAY = 84;        // width of one passenger bay
int FLOOR = 372;     // y position of the floor

ArrayList<Passenger> people = new ArrayList<Passenger>();
boolean ok = false;
int sel = 0;
float camX = 0;

boolean[] show = { true, true, true, true, true };
String[] LAYERS = { "Train type", "Position", "Activity", "Audio device", "Bag" };

color UG = #1E388C;    // Underground
color OG = #EC7E20;    // Overground

String[] ACT      = { "phone", "book", "listen", "talk", "makeup", "gam", "drink" };
String[] ACT_NAME = { "Phone", "Book", "Listening", "Talking", "Makeup", "Gaming", "Drinking" };
color[]  ACT_COL  = { #5AC8FF, #F5CD5A, #6EE6A0, #FF6973, #F587C3, #B991FF, #82F0E1 };

String[] AUD      = { "bud", "earphone", "headphone" };
String[] AUD_NAME = { "Earbuds", "Earphones", "Headphones" };
float[]  AUD_R    = { 14, 16.5, 19.5 };
color[]  AUD_COL  = { #BEFF3C, #FFFFFF, #FF3CAA };


class Passenger {
  String train, pos, act, audio, bag;
  Passenger(TableRow r) {
    train = cell(r, 0);
    pos   = cell(r, 1);
    act   = cell(r, 2);
    audio = cell(r, 3);
    bag   = cell(r, 4);
  }
}

String cell(TableRow r, int i) {
  String s = r.getString(i);
  return (s == null) ? "" : s.trim();
}

// does the text contain a word? (ignores capitals, so typos like "Undergroud" still work)
boolean has(String s, String word) {
  return s.toLowerCase().contains(word);
}

// position of the first matching word in a list, or -1
int find(String s, String[] words) {
  for (int i = 0; i < words.length; i++) {
    if (has(s, words[i])) return i;
  }
  return -1;
}


void setup() {
  size(1100, 660);
  smooth(4);
  textFont(createFont("SansSerif", 12));

  Table t = loadTable(DATA_FILE, "header,csv");
  if (t != null && t.getColumnCount() >= 5) {
    for (TableRow r : t.rows()) people.add(new Passenger(r));
  }
  ok = people.size() > 0;
}

void draw() {
  background(12, 14, 22);
  if (!ok) {
    fill(255);
    textAlign(CENTER, CENTER);
    textSize(16);
    text("Put " + DATA_FILE + " in this sketch's data folder", width / 2, height / 2);
    return;
  }

  // slide the carriage towards the selected passenger
  float maxCam = 120 + BAY * people.size() - width;
  camX = lerp(camX, constrain(60 + BAY * (sel + 0.5) - width / 2, 0, maxCam), 0.14);

  // carriage shell
  fill(26, 29, 42);
  stroke(70, 80, 115);
  strokeWeight(3);
  rect(20 - camX, 56, 80 + BAY * people.size(), 342, 36);

  for (int i = 0; i < people.size(); i++) {
    float x = 60 + BAY * (i + 0.5) - camX;
    if (x > -BAY && x < width + BAY) drawPassenger(people.get(i), i, x);
  }

  drawTitle();
  drawKey();
  drawInfo();
}


void drawPassenger(Passenger p, int i, float x) {
  boolean stand = show[1] && has(p.pos, "stand");   // position layer off = everyone looks the same
  float bodyY = stand ? FLOOR - 54 : FLOOR - 62;
  float headY = stand ? FLOOR - 113 : FLOOR - 91;
  float left = x - BAY / 2;

  // TRAIN TYPE = colour of the bay
  noStroke();
  if (!show[0]) fill(44, 48, 68);
  else if (has(p.train, "under")) fill(UG);
  else fill(OG);
  rect(left + 1, 62, BAY - 2, 330);
  fill(255, 26);
  rect(left + 9, 72, BAY - 18, 48, 6);                 // window
  fill(16, 18, 28);
  rect(left, FLOOR, BAY, 20);                          // floor
  fill(52, 57, 80);
  rect(left, FLOOR - 44, BAY, 44);                     // bench
  fill(125, 132, 156);
  textAlign(CENTER, CENTER);
  textSize(10);
  text(i + 1, x, FLOOR + 10);

  // hand rail (and a strap if standing)
  stroke(185, 190, 208);
  strokeWeight(4);
  line(left, 140, left + BAY, 140);
  if (stand) {
    strokeWeight(2);
    line(x, 140, x, headY - 27);
  }

  // POSITION = circle (sitting) or rectangle (standing)
  noStroke();
  color c = color(110, 114, 130);
  if (show[1]) c = stand ? color(150, 100, 200) : color(40, 150, 150);
  fill(c);
  if (stand) rect(x - 17, bodyY - 48, 34, 96, 12);
  else ellipse(x, bodyY, 40, 40);
  fill(lerpColor(c, color(255), 0.4));
  ellipse(x, headY, 20, 20);                           // head

  // AUDIO = ring round the head (dashed = wired)
  int a = show[3] ? find(p.audio, AUD) : -1;
  if (a >= 0) ring(x, headY, AUD_R[a], a == 2 ? 4 : 3, has(p.audio, "wired"), AUD_COL[a]);

  // ACTIVITY = badge with a symbol
  if (show[2]) {
    int k = find(p.act, ACT);
    noStroke();
    fill(k >= 0 ? ACT_COL[k] : color(120, 124, 138));
    ellipse(x, bodyY, 24, 24);
    symbol(k, x, bodyY);
  }

  // BAG
  if (show[4]) bag(p.bag, x, stand, bodyY);

  // selected passenger
  if (i == sel) {
    noFill();
    stroke(255);
    strokeWeight(3);
    rect(left + 2, 63, BAY - 4, 328, 4);
  }
}

void ring(float x, float y, float r, float w, boolean wired, color c) {
  noFill();
  stroke(c);
  strokeWeight(w);
  if (wired) {
    for (int a = 0; a < 8; a++) arc(x, y, 2 * r, 2 * r, a * QUARTER_PI, a * QUARTER_PI + 0.45);
  } else {
    ellipse(x, y, 2 * r, 2 * r);
  }
}

void bagShape(float x, float y) {
  strokeWeight(1.5);
  stroke(70, 52, 34);
  noFill();
  arc(x, y - 8, 12, 12, PI, TWO_PI);                   // handle
  fill(246, 238, 214);
  rect(x - 11, y - 8, 22, 16, 4);
}

void bag(String b, float x, boolean stand, float bodyY) {
  if (has(b, "lap")) bagShape(stand ? x + 22 : x + 17, stand ? bodyY + 24 : FLOOR - 54);
  else if (has(b, "floor")) bagShape(x + 30, FLOOR - 9);
  else if (has(b, "back")) bagShape(x - 24, bodyY);
  else if (has(b, "seat")) bagShape(x - 27, FLOOR - 52);
  else if (has(b, "shoulder")) {
    float top = stand ? bodyY - 48 : bodyY - 20;
    float y = top + (stand ? 46 : 30);
    stroke(70, 52, 34);
    strokeWeight(2);
    line(x - 5, top + 3, x + 22, y - 8);               // strap
    bagShape(x + 24, y);
  }
}

// activity symbols, drawn on top of the coloured badge (k = number in the ACT list)
void symbol(int k, float x, float y) {
  noFill();
  stroke(14, 18, 32);
  strokeWeight(1.6);
  if (k == 0) rect(x - 4, y - 7, 8, 14, 2);                                        // phone
  if (k == 1) { rect(x - 8, y - 5, 7, 10); rect(x + 1, y - 5, 7, 10); }            // book
  if (k == 2) { line(x + 1, y + 4, x + 1, y - 6); line(x + 1, y - 6, x + 5, y - 3);
                fill(14, 18, 32); ellipse(x - 2, y + 4, 6, 5); }                   // music note
  if (k == 3) { fill(14, 18, 32); rect(x - 7, y - 6, 14, 10, 3);
                triangle(x - 4, y + 3, x - 5, y + 8, x + 1, y + 3); }              // speech bubble
  if (k == 4) { fill(14, 18, 32); rect(x - 3, y + 1, 6, 7); rect(x - 2, y - 6, 4, 6); }  // lipstick
  if (k == 5) { rect(x - 8, y - 4, 16, 9, 4); line(x - 5, y + 0.5, x - 1.5, y + 0.5);
                line(x - 3.2, y - 1.2, x - 3.2, y + 2.2); }                        // controller
  if (k == 6) { quad(x - 5, y - 4, x + 5, y - 4, x + 3.5, y + 7, x - 3.5, y + 7);
                line(x + 1, y - 4, x + 3, y - 8); }                                // cup
}


// ---------- text, key and details ----------
void drawTitle() {
  fill(235, 238, 250);
  textAlign(LEFT, CENTER);
  textSize(20);
  text("THE CARRIAGE", 24, 22);
  fill(130, 138, 165);
  textSize(11);
  text("LEFT / RIGHT move along   |   UP / DOWN jump 10   |   keys 1-5 or click a button to switch a layer on / off   |   0 all on", 24, 42);
}

void label(String s, float x, float y) {
  fill(215, 220, 238);
  textAlign(LEFT, CENTER);
  textSize(11);
  text(s, x, y);
}

void keyRing(float x, float y, float r, float w, boolean wired, color c, String s) {
  noStroke();
  fill(170, 176, 198);
  ellipse(x, y, 10, 10);
  ring(x, y, r, w, wired, c);
  label(s, x + r + 8, y);
}

void drawKey() {
  noStroke();
  fill(16, 19, 31);
  rect(0, 418, width, height - 418);

  // on / off buttons
  for (int i = 0; i < 5; i++) {
    float bx = 24 + i * 152;
    fill(show[i] ? color(60, 70, 110) : color(30, 34, 52));
    stroke(show[i] ? color(150, 160, 210) : color(60, 66, 90));
    strokeWeight(1.5);
    rect(bx, 430, 142, 26, 8);
    fill(show[i] ? 255 : 110);
    textAlign(CENTER, CENTER);
    textSize(12);
    text((i + 1) + "  " + LAYERS[i] + (show[i] ? "  ON" : "  OFF"), bx + 71, 443);
  }

  // key rows (only for layers that are switched on)
  float y = 496;
  float x0 = 140;
  noStroke();
  if (show[0]) {
    fill(UG); rect(x0, y - 8, 26, 16, 3);       label("Underground", x0 + 34, y);
    fill(OG); rect(x0 + 150, y - 8, 26, 16, 3); label("Overground", x0 + 184, y);
    y += 36;
  }
  if (show[1]) {
    fill(40, 150, 150);  ellipse(x0 + 13, y, 22, 22);     label("Sitting (circle)", x0 + 34, y);
    fill(150, 100, 200); rect(x0 + 157, y - 11, 14, 22, 5); label("Standing (rectangle)", x0 + 184, y);
    y += 36;
  }
  if (show[2]) {
    for (int k = 0; k < ACT.length; k++) {
      float x = x0 + k * 84;
      noStroke();
      fill(ACT_COL[k]);
      ellipse(x + 12, y, 24, 24);
      symbol(k, x + 12, y);
      label(ACT_NAME[k], x + 30, y);
    }
    y += 36;
  }
  if (show[3]) {
    for (int k = 0; k < 3; k++) keyRing(x0 + 14 + k * 110, y, AUD_R[k] * 0.6, k == 2 ? 3 : 2.5, false, AUD_COL[k], AUD_NAME[k]);
    keyRing(x0 + 350, y, 10, 3, true, color(200, 205, 222), "Dashed ring = wired");
    keyRing(x0 + 500, y, 10, 3, false, color(200, 205, 222), "Solid ring = wireless");
    y += 36;
  }
  if (show[4]) {
    String[] where = { "Lap", "Floor", "Back", "Shoulder", "Seat" };
    for (int k = 0; k < where.length; k++) {
      bagShape(x0 + 11 + k * 100, y);
      label(where[k], x0 + 30 + k * 100, y);
    }
  }

  // row names
  fill(140, 148, 175);
  textSize(10);
  textAlign(LEFT, CENTER);
  float ry = 496;
  for (int i = 0; i < 5; i++) {
    if (!show[i]) continue;
    text(LAYERS[i].toUpperCase(), 24, ry);
    ry += 36;
  }
}

void drawInfo() {
  Passenger p = people.get(sel);
  String[] heads = { "Train", "Position", "Activity", "Audio", "Bag" };
  String[] vals = { p.train, p.pos, p.act, p.audio, p.bag };

  fill(24, 28, 46);
  stroke(60, 68, 98);
  strokeWeight(1.5);
  rect(846, 430, 230, 214, 12);
  noStroke();
  fill(235, 238, 250);
  textAlign(LEFT, CENTER);
  textSize(13);
  text("PASSENGER " + (sel + 1) + " of " + people.size(), 862, 454);
  for (int i = 0; i < 5; i++) {
    fill(130, 138, 165);
    textSize(11);
    text(heads[i], 862, 494 + i * 28);
    fill(235, 238, 250);
    textSize(12);
    text(vals[i], 930, 494 + i * 28);
  }
}


// ---------- controls ----------
void keyPressed() {
  if (!ok) return;
  if (key == CODED) {
    if (keyCode == RIGHT) sel++;
    if (keyCode == LEFT)  sel--;
    if (keyCode == UP)    sel += 10;
    if (keyCode == DOWN)  sel -= 10;
    sel = constrain(sel, 0, people.size() - 1);
  }
  if (key >= '1' && key <= '5') show[key - '1'] = !show[key - '1'];
  if (key == '0') {
    for (int i = 0; i < 5; i++) show[i] = true;
  }
}

void mousePressed() {
  if (!ok) return;
  if (mouseY > 56 && mouseY < 398) {            // click a passenger
    sel = constrain(floor((mouseX + camX - 60) / BAY), 0, people.size() - 1);
  }
  for (int i = 0; i < 5; i++) {                 // click an on / off button
    float bx = 24 + i * 152;
    if (mouseX > bx && mouseX < bx + 142 && mouseY > 430 && mouseY < 456) show[i] = !show[i];
  }
}
