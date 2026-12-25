# Stata Creative Coding

Christmas cards and interactive experiments from Korea to the Statalist community · December 2026

## Dancing with Residuals

Both animations are silent and run in a browser. Use the links below to watch, or download a single do-file and run it in a writable folder. Stata and Mata generate the data, and JavaScript draws the dancers. Each do-file replaces its corresponding HTML file.

| Part I · Dancing with Residuals | Part II · Five Dancers, One Mean |
|:---:|:---:|
| [![Dancer and fitted line](christmas-2026/05-dancing-with-residuals/Dancing_with_Residuals.png)](https://renegade68.github.io/stata-creative-coding/christmas-2026/05-dancing-with-residuals/Regression.html?v=3) | [![Five dancers and their signed deviations](christmas-2026/06-five-dancers/Ensemble.png)](https://renegade68.github.io/stata-creative-coding/christmas-2026/06-five-dancers/Ensemble.html?v=3) |
| [Watch Part I](https://renegade68.github.io/stata-creative-coding/christmas-2026/05-dancing-with-residuals/Regression.html?v=3) · [residuals.do](christmas-2026/05-dancing-with-residuals/residuals.do) | [Watch Part II](https://renegade68.github.io/stata-creative-coding/christmas-2026/06-five-dancers/Ensemble.html?v=3) · [ensemble.do](christmas-2026/06-five-dancers/ensemble.do) · [ensemble.dta](christmas-2026/06-five-dancers/ensemble.dta) |

[Simple comparison for Part I](https://renegade68.github.io/stata-creative-coding/christmas-2026/05-dancing-with-residuals/Compare.html) · [Simple comparison for Part II](https://renegade68.github.io/stata-creative-coding/christmas-2026/06-five-dancers/Compare.html)

These comparison pages work without JavaScript. Choose a percentage to compare the same data at different residual sizes.

**Part I** — Run `do residuals.do` and open `Regression.html`. Each of the solo dancer’s 2,695 particles has a simulated data pair. Move **Residual size** to 50% to place each point halfway between its original and fitted values at the same x. Stata checks the Mata fit against `regress`. Set `local showplot 1` to see the original plot in Stata.

**Part II** — Run `do ensemble.do` and open `Ensemble.html`. Select **Compare** to freeze frame 43, then try 0%, 100% and 200%. The animation uses eight simulated movement variables for five dancers at each of 144 frames. Each variable is reconstructed as its frame mean plus the selected multiple of its residual. The bars show the deviation of each right upper arm angle in degrees.

The optional dataset contains 720 rows. The columns prefixed with `mu_` and `e_` hold frame means and residuals. To regenerate the dataset, set `local savedata 1` and run the do-file in a folder without an existing `ensemble.dta`.

## Christmas cards

| 01 · Christmas Tree | 02 · Moonlight in Mata | Christmas Globe · Texas |
|:---:|:---:|:---:|
| ![A snowy tree under a bright moon](christmas-2026/01-christmas-tree/Merry_Christmas.gif) | ![A puppy turns into a wolf in the moonlight](christmas-2026/02-moonlight-in-mata/Moonlight_Mata.gif) | ![A glass ornament lit by airport connections](christmas-2026/04-texas-globe/Christmas_card.png) |
| [Draw the tree](christmas-2026/01-christmas-tree) | [Explore roundoff](christmas-2026/02-moonlight-in-mata) | [Build the globe](christmas-2026/04-texas-globe) |

[View the gallery](https://renegade68.github.io/stata-creative-coding/) · [Turn the Christmas globe](https://renegade68.github.io/stata-creative-coding/christmas-2026/04-texas-globe/Christmas.html)

**To view the cards offline**, choose **Code → Download ZIP**, extract the archive and open `index.html` in a browser. Select the globe and drag it to turn the Earth. All the examples work offline.

**To make your own copy in Stata**, change the working directory to the corresponding folder under `christmas-2026` and run the entire do-file. The examples use Stata 16 syntax and were tested with Stata/SE 19 on macOS.

### 01 · Christmas Tree

Run `do christmas.do`. Mata draws every pixel and writes the animated GIF, including the color palette and LZW compression. Try changing `zoom` to 1 or increasing `delay` to slow the snow. Both GIF scripts keep existing files and number subsequent renders.

### 02 · Moonlight in Mata

Run `do moonlight.do`. A puppy becomes a wolf when the largest absolute entry of the deviation from the identity exceeds a storytelling threshold of 1e−8.

Run `do roundoff.do` to see what happens as the first row of A grows by powers of ten. In exact arithmetic, both expressions give the identity for nonsingular A.

```stata
mata:
A = (7e12, 3e12 \ 2, 4)
max(abs(A*luinv(A) - I(2)))
max(abs(lusolve(A', A')' - I(2)))
end
```

The second expression solves XA = A. The errors depend on scaling and floating-point arithmetic. Either expression can give the smaller error in this example.

### Christmas Globe · Two departures

Choose [Texas](christmas-2026/04-texas-globe) or [the original Incheon edition](christmas-2026/03-christmas-globe). Work inside that folder. Open `Christmas.html` directly or run `do card.do` to rebuild it from `lights.csv` and `ornament.tpl`. This replaces the HTML file. Stata and Mata prepare the network data. JavaScript and SVG animate the ornament in the browser.

The Texas edition starts with a star over College Station, home of StataCorp. The opening light travels symbolically to Houston (IAH). College Station is outside the 700-airport sample, so the hop count starts at IAH. Incheon is one hop away and gets a second spotlight as Santa passes.

| Starting airport | 1 hop | 2 hops | 3 hops | Including origin |
|---|---:|---:|---:|---:|
| Houston (IAH) | 116 | 518 | 65 | 700 |
| Incheon (ICN) | 109 | 538 | 52 | 700 |

We treat the 2014 routes as undirected. Each airport after the origin gets one parent in the preceding layer, giving 699 links for 700 lights. The strongest link in either direction wins, with ties settled by dataset order. The column `source0` counts rows from zero.

**Optional network rebuild** — Save your work and start a fresh Stata session. With [Thomas U. Grund’s nwcommands](https://nwcommands.org/) installed (tested with 3.62), run `do routes.do` and then `do card.do`. The first command replaces the data and network in memory and overwrites `lights.csv`. It uses a local `airlines.nwdta` if available or downloads the airlines example.

### Credits

The globe was inspired by Thomas U. Grund’s nwglobe. The airport database is derived from [OpenFlights](https://openflights.org/data) via nwcommands. The derived database in `lights.csv` and its embedded copy are available under the [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Public-domain coastlines come from [Natural Earth](https://www.naturalearthdata.com/) via nwglobe.

Merry Christmas from Korea!  
Choonjoo
