---
title: "Timeout User Guide"
author: "Matthew Benedict"
date: "9 December 2025"
output: 
  pdf_document
header-includes:
  \usepackage{xurl}
  \usepackage{endnotes}
  \usepackage[most]{tcolorbox}
  \renewtcolorbox{quotation}{enhanced,interior empty,frame empty,borderline west={1pt}{0pt}{black}}

---

# Seleucid Era reckoning

The alignment of these four months renders
the assimilation of the two [Babylonian and Macedonian] systems complete
and proves that the Macedonians had unambiguously adopted the Babylonian intercalary scheme prior to 323 B.C.
However, there remained a minor but notable difference between the two calendars.
While the Babylonian began the year with 1 Nisanu in the spring,
the Macedonian started six months earlier with 1 Dios [Tašrītu] in autumn.
This meant that the first six Babylonian months had the same year number
as those in the second half of the Macedonian year while the ones in the second half
of the Babylonian remained one year behind those in the first half of the Macedonian calendar.
...
Shortly after, in 311 B.C., he [King Seleucus] began enumerating his satrapal years in Babylon. 
This point later became the antedated epoch of the Seleucid era according to the Babylonian reckoning (SEB).
...
After assuming the royal title in 305/4 B.C., Selucus I backdated his first regnal year
to 1 Nisanu 311 B.C. on the Babylonian calendar.
At the same time, he employed the Macednonian reckoning and pushed his accession year
to 1 Dios 312 B.C. (owing to the difference between the Macedonian and Babylonian beginnings of the calendar year).
This began the antedated epoch of the Seleucid Era
according to the Macedonian calendar (SEM).\endnote{G.R. Farhad Assar (2003).
"Parthian Calendars at Babylon and Seleucia on the Tigris", available at:
\url{https://www.jstor.org/stable/4300642}}

# History of clocks

The invention of the pendulum clock increased the accuracy of clocks roughly 60-fold.
Firstly, this meant that clocks began to show minutes and seconds with the increased precision,
defined as their respective fractions of a day.
Secondly, the improved accuracy at a fixed rate allowed clocks to shift
from measuring apparent solar time to mean solar time.
In 1665, Huygens first published results using a clock to calculate the equation of time
(annnual variation in the difference between these).
The relationship enabled astronomers to use the stars to measure sidereal time,
which provided an accurate method for setting clocks.

In 1847, difficulties with neighboring cities observing different local time became
exaggerated with the spread of railway transport.
As a result, British railway companies adopted Greenwich mean time across the island of Britain.

In 1869, Dowd's original concept was to create one time zone, like Great Britain,
using Washington, D.C. as the national meridian.
Dowd recommended that cities and towns could use their local time and railroads would use Railway Time.

In 1872, to avoid further argument on the position of the meridian (for instance, some wanted it in New York),
Dowd sought a more neutral location and recommended Greenwich Mean Time.
In 1873, a group of railroad managers and supervisors came together
at the General Time Convention and passed a vote commending Dowd's work.

According to Fleming (1876)\endnote{Mario Creet (1990).
"Sandford Fleming and Universal Time", available at:
\url{https://www.erudit.org/fr/revues/scientia/1990-v14-n1-2-scientia3118/800302ar.pdf}}
other subdivisions of the day were used elsewhere,
e.g. China into 12 parts then 8 parts,
and Japan into sunrise, noon, sunset, and midnight, and these into 3 hours, and these into 12 parts.
Fleming builds on Dowd's work and proposes an international standard time
owing to the combined effects of rapid rail and ship travel,
dividing the world into meridianal letters every 15 degrees of longitude,
analogous to modern time zones.\endnote{Sandford Fleming (1876).
"Uniform Non-Local Time", available at:
\url{https://archive.org/details/cihm_03138}}

At the General Time Convention of October 1883, the new standards were unanimously approved.
At noon on November 18, 1883 at the 75th meridian (precisely GMT minus 5 hours, meridian of Eastern Time),
the railroads changed over to the new time standards to be known as "Railroad and Telegraph Time."

The development of Universal Time began at the International Meridian Conference (26 countries participating),
held in October 1884 in Washington, D.C., in the United States, to determine a prime meridian for international use.
At the end of this conference, on 22 October 1884, the recommended base reference for world time, the "universal day",
was announced to be the local mean solar time at the Royal Observatory in Greenwich,
counted from 0 hours at Greenwich mean midnight.

The minimum value of $\Delta$T was approximately January 1, 1893.\endnote{IERS Rapid Service / Prediction Center at the U.S. Naval Observatory.
Delta T (TT-UT1) values from the McCarthy and Babcock (1986) paper, available at:
\url{https://maia.usno.navy.mil/ser7/historic_deltat.data}}
Note that prior proleptic leap seconds are usually negative,
and later leap seconds are usually positive.\endnote{John Sauter (2025).
"Extending Coordinated Universal Time to Dates Before 1972", available at:
\url{https://www.systemeyescomputerstore.com/leap_seconds/proleptic_UTC.pdf}}

11th CGPM (1960) Resolution 9 definition of the SI second:

\begin{quotation}
The second is the fraction 1/31 556 925.9747 of the tropical year for 1900 January 0 at 12 hours ephemeris time.
\end{quotation}

International Atomic Time (TAI) was set equal to UT2 at 1 January 1958 0:00:00.
This established DTAI, as the accumulated $\Delta$T since the ephemeris epoch (also used for TT)
was already about 32.18 seconds.
For continuity reasons, 1977 January 1.000 3725 (00:00:32.184) TT = 1977 January 1.000 0000 TAI.

When the Coordinated Universal Time (UTC) standard was instituted in 1960, based on atomic clocks,
it was felt necessary to maintain agreement with UT, which, until then,
had been the reference for broadcast time services.
The rate of UTC atomic clocks was offset 
from a pure atomic time scale by the BIH to remain synchronized with UT2,
a practice known as the "rubber second".
This practice undoubtedly predates international coordination of UT
and thus meaningful usage of the term UTC.
For this reason, the starting date may be variously given as 1960 by international agreement,
or as 1961 when the BIH began to oversee this international coordination.
\endnote{E.F. Arias, B. Guinot, T.J. Quinn (2003).
"Rotation of the Earth and Time scales", available at:
\url{https://www.ucolick.org/~sla/leapsecs/torino/arias_3.pdf}}
On occasion it was necessary to reset the UTC clock by
$\frac{1}{10}$ second ($\frac{1}{20}$ second before 1963) in order to stay
within the specified tolerances. Also, by international agreement,
the offsets in clock rate were constrained to be an integral multiple of
5 parts per billion (1 part per billion before 1963).\endnote{James Barnes (1973).
"Basic Concepts of Precise Time and Frequency", available at:
\url{https://nvlpubs.nist.gov/nistpubs/Legacy/MONO/nbsmonograph140.pdf}}

13th CGPM (1967) Resolution 1 definition of the SI second:

\begin{quotation}
The second is the duration of 9 192 631 770 periods of the radiation corresponding to
the transition between the two hyperfine levels of the ground state of the caesium 133 atom.
\end{quotation}

In 1972, the leap-second system was introduced so that the UTC seconds
could be set exactly equal to the standard SI second,
while still maintaining the UTC time of day and changes of UTC date synchronized with those of UT1.
By then, the UTC clock was already 10 seconds behind TAI, which had been synchronized with UT1 in 1958,
but had been counting true SI seconds since then.
The historical behavior of the offset TAI-UTC (or its earlier equivalents)
from 1958 to 1972 is provided in Appendix A.

## Deficient Definitions

Operating systems diverge in their implementations of leap seconds:

* Windows supports known leap seconds starting with Windows Server 2019 and Windows 10 October 2018 Update.\endnote{Microsoft.
Available at:
\url{https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/support-for-leap-second}}
During a positive addition of 1 second, an app in compatibility mode will observe
a clock slowdown to 50% rate for the last ordinary UTC second and positive leap second
to last 1 second combined.
The `FILETIME` structure will begin to account for future known leap seconds,
unless this support is disabled via registry key for compatibility.\endnote{Daniel Havey (2019).
"Leap Seconds for the AppDev: What you should know". Available at:
\url{https://techcommunity.microsoft.com/blog/networkingblog/leap-seconds-for-the-appdev-what-you-should-know/339813}}
* Unix time experiences a discontinuity at leap seconds.
A strictly conforming POSIX.1 system repeats the Unix time
for the second following a positive leap second during the leap second,
and skips the invalid Unix time for a negative leap second.
Some Linux systems instead repeat the Unix time preceding the leap second.\endnote{Meinberg.
"Leap Second Handling by the Linux Kernel". Available at:
\url{https://kb.meinbergglobal.com/kb/time_sync/leap_seconds/leap_second_information/leap_second_handling_by_the_linux_kernel}}\endnote{David Madore (2010).
"The Unix leap second mess". Available at:
\url{http://www.madore.org/~david/computers/unix-leap-seconds.html}}
* As of January 2017, Apple platforms such as macOS, iOS, etc., do not support leap seconds,
and resynchronize to UTC normally after the discontinuity occurs.\endnote{Keio University (2016).
"Introduction of a Leap Second". Available at:
\url{https://www.sc.itc.keio.ac.jp/en/news_20170101_leapsecond.html}}
* According to Neil deGrasse Tyson in 2012,
many Android devices at the time incorrectly reported true GPS time, which has no leap seconds, as UTC.\endnote{Dylan Love (2012).
"The Time On Your Android Phone Is Incorrect, Says Super Genius". Available at:
\url{https://www.businessinsider.com/neil-degrasse-tyson-the-time-on-your-android-phone-is-incorrect-2012-3}}
* Google and AWS use a 24-hour smear from noon UTC on the day of the leap second
until noon UTC on the day after the leap second.\endnote{Google.
"Leap Smear". Available at:
\url{https://developers.google.com/time/smear}}

The standards-conformant definition of a leap second is:\endnote{\url{https://www.itu.int/dms_pubrec/itu-r/rec/tf/R-REC-TF.460-6-200202-I!!PDF-E.pdf}}

\begin{quotation}
\begin{enumerate}
\item A positive or negative leap-second should be the last second of a UTC month, but first
preference should be given to the end of December and June, and second preference to the end of
March and September.
\item A positive leap-second begins at 23h 59m 60s and ends at 0h 0m 0s of the first day of the
following month. In the case of a negative leap-second, 23h 59m 58s will be followed one second
later by 0h 0m 0s of the first day of the following month (see Annex 3).
\item The IERS should decide upon and announce the introduction of a leap-second, such an
announcement to be made at least eight weeks in advance.
\end{enumerate}
\end{quotation}

Deficient definitions:

\begin{quotation}
\begin{enumerate}
\item Proleptic UTC time is a discontinuous time scale that proceeds at the fixed rate of the SI second.
In conformance with CCIR Recommendation 460, UTC time shall be adjusted in steps of exactly one second,
when necessary to maintain approximate agreement with Universal Time (UT).
These steps are discontinuities called leap seconds.
The timescale is defined at all non-leap seconds, where 1972 January 1 00:00:00 UTC is the moment
that historic UTC time began conformance to CCIR Recommendation 460, that is,
the moment that a correction of 0.107 758 seconds had been completed to historic UTC time.\endnote{CCIR Recommendation 460, available at:
\url{https://www.ucolick.org/~sla/leapsecs/CCIRrec460.pdf}}
\item A leap second is a discontinuity in UTC time. A sufficient platform implementation may:
    \begin{enumerate}
    \item Introduce the discontinuity at the last possible instant before the time of the discontinuity is reached.
    \item The platform time adjusts the rate of the seconds
    from noon UTC before the discontinuity to noon UTC after the discontinuity,
    in order that 86,400 platform seconds elapse during the period.
    \item The platform time is a constant offset from TAI.
    Periodic corrections to the platform time may adjust for inaccuracy compared to a frequency standard,
    but may never alter the offset from TAI.
    \end{enumerate}
\item A platform implementation is deficient by altering the offset from TAI stochastically,
that is, if the platform time never introduces the discontinuity,
but relies on platform time corrections to maintain agreement with UTC.
\item To minimize the error incurred on a deficient platform if proper time cannot be obtained,
the seconds of a deficient platform must be adjusted
from noon UTC before the discontinuity to noon UTC after the discontinuity,
in order that the number of uncorrected platform seconds that elapse during the period
equals the number of UTC seconds of the period.
Notice of the adjustment and the leap second must be provided along with the estimated time.
\end{enumerate}
\end{quotation}

## Appendix A: TAI $-$ UTC tables from 1958 to 1972

Note that positive rates such as $1.000 000 015$ indicates that the UTC clock
runs slow by 15 nanoseconds per SI second:

* $(1.000 000 013 - 1)(86400) = 0.001 123 2$
* $(1.000 000 015 - 1)(86400) = 0.001 296$
* $(1.000 000 030 - 1)(86400) = 0.002 592$

For convenience, the relevant Julian dates are as follows:

* MJD 36204 = January 1, 1958
* MJD 36569 = January 1, 1959
* MJD 36934 = January 1, 1960
* MJD 37300 = January 1, 1961
* MJD 37665 = January 1, 1962
* MJD 38761 = January 1, 1965
* MJD 39126 = January 1, 1966

An extension of the table of TAI $-$ UTC from 1958 to 1961 is reproduced here:\endnote{Daan Leijen (2016).
"Default Leap Seconds pre '72" from the Koka programming language, available at:
\url{https://github.com/koka-lang/koka/blob/48152d193fd38af122ad92b1e4b69f267fde718d/lib/std/time/utc.kk\#L873-L918}}
\endnote{P.K. Seidelmann, B. Guinot, and L.E. Doggett (1992).
"Time" from "Explanatory Supplement to the Astronomical Almanac", available at:
\url{https://books.google.com/books?id=uJ4JhGJANb4C&pg=PA86}}

| Start Date | Start DTAI | End DTAI | Rule | Change |
| --- | --- | --- | --- | --- |
| 1958 Jan. 01 | 0.000 000 s | 0.010 866 s | 0.000 000 s + (MJD $-$ 36 204) $\times$ 0.000 734 58 s | Rate is 8.5 ns/sec |
| 1958 Jan. 15, 19:00 | 0.030 866 s | 0.046 292 s | 0.020 000 s + (MJD $-$ 36 204) $\times$ 0.000 734 58 s | Leap $+0.02$ second |
| 1958 Feb. 05, 19:00 | 0.066 292 s | 0.076 576 s | 0.040 000 s + (MJD $-$ 36 204) $\times$ 0.000 734 58 s | Leap $+0.02$ second |
| 1958 Feb. 19, 19:00 | 0.096 576 s | 0.132 570 s | 0.060 000 s + (MJD $-$ 36 204) $\times$ 0.000 734 58 s | Leap $+0.02$ second |
| 1958 Apr. 09, 19:00 | 0.152 570 s | 0.198 849 s | 0.080 000 s + (MJD $-$ 36 204) $\times$ 0.000 734 58 s | Leap $+0.02$ second |
| 1958 Jun. 11, 19:00 | 0.218 849 s | 0.234 275 s | 0.100 000 s + (MJD $-$ 36 204) $\times$ 0.000 734 58 s | Leap $+0.02$ second |
| 1958 Jul. 02, 19:00 | 0.254 275 s | 0.264 559 s | 0.120 000 s + (MJD $-$ 36 204) $\times$ 0.000 734 58 s | Leap $+0.02$ second |
| 1958 Jul. 16, 19:00 | 0.284 559 s | 0.356 548 s | 0.140 000 s + (MJD $-$ 36 204) $\times$ 0.000 734 58 s | Leap $+0.02$ second |
| 1958 Oct. 22, 19:00 | 0.376 548 s | 0.402 258 s | 0.160 000 s + (MJD $-$ 36 204) $\times$ 0.000 734 58 s | Leap $+0.02$ second |
| 1958 Nov. 26, 19:00 | 0.422 258 s | 0.442 827 s | 0.180 000 s + (MJD $-$ 36 204) $\times$ 0.000 734 58 s | Leap $+0.02$ second |
| 1958 Dec. 24, 19:00 | 0.462 827 s | 0.468 122 s | 0.200 000 s + (MJD $-$ 36 204) $\times$ 0.000 734 58 s | Leap $+0.02$ second |
| 1959 Jan. 01 | 0.468 122 s | 0.492 134 s | 0.468 122 s + (MJD $-$ 36 569) $\times$ 0.000 8640 s | Rate is 10 ns/sec |
| 1959 Jan. 28, 19:00 | 0.512 134 s | 0.536 326 s | 0.488 122 s + (MJD $-$ 36 569) $\times$ 0.000 8640 s | Leap $+0.02$ second |
| 1959 Feb. 25, 19:00 | 0.556 326 s | 0.590 022 s | 0.508 122 s + (MJD $-$ 36 569) $\times$ 0.000 8640 s | Leap $+0.02$ second |
| 1959 Apr. 05, 19:00 | 0.610 022 s | 0.733 574 s | 0.528 122 s + (MJD $-$ 36 569) $\times$ 0.000 8640 s | Leap $+0.02$ second |
| 1959 Aug. 26, 19:00 | 0.753 574 s | 0.783 814 s | 0.548 122 s + (MJD $-$ 36 569) $\times$ 0.000 8640 s | Leap $+0.02$ second |
| 1959 Sep. 30, 19:00 | 0.803 814 s | 0.834 054 s | 0.568 122 s + (MJD $-$ 36 569) $\times$ 0.000 8640 s | Leap $+0.02$ second |
| 1959 Nov. 04, 19:00 | 0.854 054 s | 0.866 150 s | 0.588 122 s + (MJD $-$ 36 569) $\times$ 0.000 8640 s | Leap $+0.02$ second |
| 1959 Nov. 18, 19:00 | 0.886 150 s | 0.910 342 s | 0.608 122 s + (MJD $-$ 36 569) $\times$ 0.000 8640 s | Leap $+0.02$ second |
| 1959 Dec. 16, 19:00 | 0.930 342 s | 0.943 482 s | 0.628 122 s + (MJD $-$ 36 569) $\times$ 0.000 8640 s | Leap $+0.02$ second |
| 1960 Jan. 01 | 0.943 482 s | 1.417 818 s | 0.943 482 s + (MJD $-$ 36 934) $\times$ 0.001 296 s | Rate is 15 ns/sec |

The table of TAI $-$ UTC from 1961 to 1972 is reproduced here:\endnote{IERS Rapid Service / Prediction Center at the U.S. Naval Observatory.
Relationship between TAI and UTC, available at:
\url{https://maia.usno.navy.mil/ser7/tai-utc.dat}}

| Start Date | Start DTAI | End DTAI | Rule |  Change | 
| --- | --- | --- | --- | --- |
| 1961 Jan. 1 | 1.422 818 s | 1.697 570 s | 1.422 818 s + (MJD $-$ 37 300) $\times$ 0.001 296 s | Rate is 15 ns/sec |
| 1961 Aug. 1 | 1.647 570 s | 1.845 858 s | 1.372 818 s + (MJD $-$ 37 300) $\times$ 0.001 296 s | Leap $-0.05$ second |
| 1962 Jan. 1 | 1.845 858 s | 2.597 2788 s | 1.845 858 s + (MJD $-$ 37 665) $\times$ 0.001 1232 s | Rate is 13 ns/sec |
| 1963 Nov. 1 | 2.697 2788 s | 2.765 794 s | 1.945 858 s + (MJD $-$ 37 665) $\times$ 0.001 1232 s | Leap $+0.1$ second |
| 1964 Jan. 1 | 2.765 794 s | 2.883 730 s | 3.240 130 s + (MJD $-$ 38 761) $\times$ 0.001 296 s | Rate is 15 ns/sec |
| 1964 Apr. 1 | 2.983 730 s | 3.082 018 s | 3.340 130 s + (MJD $-$ 38 761) $\times$ 0.001 296 s | Leap $+0.1$ second |
| 1964 Sep. 1 | 3.182 018 s | 3.440 130 s | 3.440 130 s + (MJD $-$ 38 761) $\times$ 0.001 296 s | Leap $+0.1$ second |
| 1965 Jan. 1 | 3.540 130 s | 3.616 594 s | 3.540 130 s + (MJD $-$ 38 761) $\times$ 0.001 296 s | Leap $+0.1$ second |
| 1965 Mar. 1 | 3.716 594 s | 3.874 706 s | 3.640 130 s + (MJD $-$ 38 761) $\times$ 0.001 296 s | Leap $+0.1$ second |
| 1965 Jul. 1 | 3.974 706 s | 4.055 058 s | 3.740 130 s + (MJD $-$ 38 761) $\times$ 0.001 296 s | Leap $+0.1$ second |
| 1965 Sep. 1 | 4.155 058 s | 4.313 170 s | 3.840 130 s + (MJD $-$ 38 761) $\times$ 0.001 296 s | Leap $+0.1$ second |
| 1966 Jan. 1 | 4.313 170 s | 6.285 682 s | 4.313 170 s + (MJD $-$ 39 126) $\times$ 0.002 592 s | Rate is 30 ns/sec |
| 1968 Feb. 1 | 6.185 682 s | 9.892 242 s | 4.213 170 s + (MJD $-$ 39 126) $\times$ 0.002 592 s | Leap $-0.1$ second |
| 1972 Jan. 1 | 10 s | N/A | 10 s | Leap +0.107 758 second. Rate is 0 |

\theendnotes

<!--

Proleptic leap seconds
Excerpted from Sauter (2025): https://www.systemeyescomputerstore.com/leap_seconds/proleptic_UTC.pdf

-->