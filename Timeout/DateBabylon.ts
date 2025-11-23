// Modified from https://xadrezo.neocities.org/babcal

const one_day = 86_400_000;

function mod(n: number, m: number): number {
  return ((n % m) + m) % m;
}

function clamp(number: number, min: number, max: number): number {
  return Math.max(min, Math.min(number, max));
}

function setDate(year: number, month: number, day: number, offset = 0): Date {
  var date = new Date(Date.UTC(year, month - 1, day, 12, 0, 0) + offset);
  date.setUTCFullYear(year);
  return date;
}

function getEpactEAS(year: number): number[] {
  var goldenNumber = mod(year, 19) + 1;

  var epactShift = (year - 1582) * 11;
  var saltusLunae = Math.floor((year - 1596) / 19) + 1;
  var _solar0 = Math.floor(year / 100) - 15;
  var _solar1 = Math.floor(year / 400) - 3;
  var solarEq = -1 * _solar0 + _solar1;
  var lunarEq =
    (Math.floor((year - 1800) / 2500) + 1) +
    (Math.floor((year - 2100) / 2500) + 1) +
    (Math.floor((year - 2400) / 2500) + 1) +
    (Math.floor((year - 2700) / 2500) + 1) +
    (Math.floor((year - 3000) / 2500) + 1) +
    (Math.floor((year - 3300) / 2500) + 1) +
    (Math.floor((year - 3600) / 2500) + 1) +
    (Math.floor((year - 3900) / 2500) + 1);

  var epact = mod(26 + epactShift + saltusLunae + solarEq + lunarEq, 30);
  var special = epact == 25 && goldenNumber > 11 ? 1 : 0;

  return [epact, special];
}

function isLongBABNoisy(year: number): number {
  year -= 1751;
  var R = mod(year, 687);

  switch (R) {
    case 684:
      R = 19;
      break;
    case 685:
      R = 20;
      break;
    case 686:
      R = 21;
      break;
    default:
      R = mod(R, 19);
  }

  return R;
}

function isLongBAB(year: number): boolean {
  var R = isLongBABNoisy(year);
  var lengthList = [
    true,
    false,
    false,
    true,
    false,
    false,
    true,
    false,
    true,
    false,
    false,
    true,
    false,
    false,
    true,
    false,
    false,
    true,
    false,
    false,
    false,
    true,
  ];
  return lengthList[R];
}

function isLongEAS(year: number): number {
  var epact = getEpactEAS(year);
  var epactN = getEpactEAS(year + 1);

  var cond1 = !(0 < epact[0] && epact[0] < 20);
  var cond2 = epact[0] == 19 && epactN[0] == 1;
  var cond3 = epact[0] == 18 && epactN[0] == 1;
  var cond4 = epact[0] == 20 && epactN[0] == 0;

  return Number(cond1) + Number(cond2) + Number(cond3) - Number(cond4);
}

function getNewMoonsEASStop(
  year: number,
  stop: boolean = false,
  stop2: boolean = false
): Date[] {
  var epact = getEpactEAS(year);
  var epactN = getEpactEAS(year + 1);
  var offset =
    one_day *
    (mod(31 - epact[0], 30) + (mod(31 - epact[0], 30) == 0 ? 30 : 0) - 1);
  var hollow =
    one_day * ((epact[0] != 0 && epact[0] < 25 - epact[1] ? -1 : 0) - epact[1]);

  var moons = [
    setDate(year, 1, 1, offset), // january
    setDate(year, 1, 31, offset + hollow), // february
    setDate(year, 3, 1, offset), // march
    setDate(year, 3, 31, offset + hollow), // april
    setDate(year, 4, 29, offset), // may
    setDate(year, 5, 29, offset + hollow), // june
    setDate(year, 6, 27, offset), // july
    setDate(year, 7, 27, offset + hollow), // august
    setDate(year, 8, 25, offset), // september
    setDate(year, 9, 24, offset + hollow), // october
    setDate(year, 10, 23, offset), // november
    setDate(year, 11, 22, offset + hollow), // december
    setDate(year, 12, 21, offset), // undecember
  ];

  // remove next year moons
  if (moons.slice(-1)[0].getUTCMonth() == 0) {
    moons.pop();
  }

  if (epact[0] == 19 && epactN[0] == 1) {
    moons.push(setDate(year, 12, 31));
  }
  if (epact[0] == 18 && epactN[0] == 1) {
    moons.push(setDate(year + 1, 1, 1));
  }
  if (epact[0] == 20 && epactN[0] == 0) {
    moons.pop();
  }

  var cond1 = isLongBAB(year - 1);
  var cond2 = isLongBABNoisy(year - 1) == 20 || isLongBABNoisy(year - 1) == 21;

  var startMonth =
    Math.min(0, Number(cond1) - Number(cond2) - isLongEAS(year - 1)) + 4;

  if (stop == true) {
    return moons.slice(0, startMonth);
  }

  moons = moons.slice(startMonth - 1);

  moons = moons.concat(getNewMoonsEASStop(year + 1, true));

  if (stop2 == true) {
    return moons;
  }

  throw "Use getNewMoonsEAS(year:) instead!";
}

function getNewMoonsEAS(year: number): number[] {
  var moons = getNewMoonsEASStop(year, false, true);

  for (let i = 1; i < moons.length - 1; i++) {
    if (
      (moons[i].valueOf() - moons[i - 1].valueOf()) / one_day == 29 &&
      (moons[i + 1].valueOf() - moons[i].valueOf()) / one_day == 31
    ) {
      moons[i] = setDate(
        moons[i].getUTCFullYear(),
        moons[i].getUTCMonth() + 1,
        moons[i].getUTCDate(),
        one_day
      );
    }
  }

  moons.pop(); // last moon needed for 31-fixing is now unnecessary

  var moonDays = [];
  for (let i = 0; i < moons.length; i++) {
    moonDays.push((moons[i].valueOf() - moons[0].valueOf()) / one_day);
  }

  moonDays.push(999);

  return moonDays;
}

function calcDateEAS(date: Date): (string | number)[] {
  var year = date.getUTCFullYear();

  var today = Math.floor(date.valueOf() / one_day);

  var monthDays = getNewMoonsEAS(year);
  var dayYear =
    today -
    Math.floor(getNewMoonsEASStop(year, false, true)[0].valueOf() / one_day);

  if (dayYear < 0) {
    year -= 1;
    monthDays = getNewMoonsEAS(year);
    dayYear =
      today -
      Math.floor(getNewMoonsEASStop(year, false, true)[0].valueOf() / one_day);
  }

  var month = 0;

  if (dayYear >= 0) {
    while (true) {
      if (dayYear >= monthDays[month] && dayYear < monthDays[month + 1]) break;
      month = month + 1;
    }
  }

  var day = dayYear - monthDays[month] + 1;

  var monthNameB: string[];
  var monthNameS: string[];

  if (isLongBABNoisy(year) != 17) {
    monthNameB = [
      "Nīsannu",
      "Ayyāru",
      "Sīmannu",
      "Du'ūzu",
      "Ābu",
      "Ulūlū",
      "Tašrītu",
      "Araḫsamna",
      "Kislīmu",
      "Ṭebētu",
      "Šabāṭu",
      "Addāru",
      "Addāru Arku",
    ];
    monthNameS = [
      "Parazaŋar",
      "Gusisa",
      "Šegušubaŋar",
      "Šunuŋun",
      "Neiziŋar",
      "Kiŋ-Innanak",
      "Dukug",
      "Apintuḫa",
      "Gangane",
      "Abe",
      "Udduru",
      "Šekinkud",
      "Dirišekinkud",
    ];
  } else {
    monthNameB = [
      "Nīsannu",
      "Ayyāru",
      "Sīmannu",
      "Du'ūzu",
      "Ābu",
      "Ulūlū",
      "Ulūlū Arku",
      "Tašrītu",
      "Araḫsamna",
      "Kislīmu",
      "Ṭebētu",
      "Šabāṭu",
      "Addāru",
    ];
    monthNameS = [
      "Parazaŋar",
      "Gusisa",
      "Šegušubaŋar",
      "Šunuŋun",
      "Neiziŋar",
      "Kiŋ-Innanak",
      "Diri-Kiŋ-Innanak",
      "Dukug",
      "Apintuḫa",
      "Gangane",
      "Abe",
      "Udduru",
      "Šekinkud",
    ];
  }

  return [day, monthNameB[month], monthNameS[month], year + 747, year + 311];
}

function convertDate(date: Date) {
  if (date.getFullYear() < -9999 || date.getFullYear() > 9999) {
    console.log("Year must be between -9999 and 9999");
  }

  var convDate = calcDateEAS(date);

  // Gregorian
  console.log(
    "Gregorian: " +
      date.getDate() +
      " " +
      date.toLocaleString("en-GB", { month: "long" }) +
      " " +
      date.getFullYear()
  );

  // Converted
  console.log(`Converted: ${convDate[0]} ${convDate[1]} ${convDate[3]} AN`);
  console.log(`Converted: ${convDate[0]} ${convDate[2]} ${convDate[4]} SE`);
}

convertDate(new Date(2025, 11 - 1, 22));
