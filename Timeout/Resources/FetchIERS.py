from astropy import units
from astropy.utils import iers
from pathlib import Path
import numpy as np
import os

# Downloads https://datacenter.iers.org/data/9/finals2000A.all
dat = iers.earth_orientation_table.get()

#posix = (dat['MJD'].value - 40587) * 86400
absolute = (dat['MJD'].value - 51910) * 86400
dat['Absolute'] = np.rint(absolute).astype(int)

dut1 = dat['UT1_UTC'].to(units.nanosecond).value
dat['DUT1'] = np.rint(dut1).astype(int)

col = ['Absolute', 'DUT1', 'UT1Flag', 'year', 'month', 'day']

path = Path(__file__).resolve().parent / "dut1.csv"
dat[col].write(path, overwrite = True)
print("Written to %s" % path)