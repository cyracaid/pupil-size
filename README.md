# pupil-size · YMTC

Convert MRC eye-tracker `.trk` logs into sample CSVs, event timelines, and YMTC marker tables.

The documentation site is trilingual; this README is English only.

**[Documentation site](https://cyracaid.github.io/pupil-size/)** · [English](https://cyracaid.github.io/pupil-size/index.html) · [한국어](https://cyracaid.github.io/pupil-size/index.ko.html) · [中文](https://cyracaid.github.io/pupil-size/index.zh.html)
· [Reference: every column](https://cyracaid.github.io/pupil-size/reference.html)

## The pipeline in one picture

```text
01_raw_trk/*.trk
  |-- trk2csv_batch --> 02_samples/*.csv          one row per sample
  |
  +-- exportEvents --> 03_events/*_events.csv    one row per event
                            |
                            +-- ymtcEventTable + TrialOrder-HK/*.xlsx
                                     |
                                     v
                               05_markers/       one row per marker (18 columns)
```

The study-side analysis scripts are distributed with the research data.
They produce `04_pupil/04_all_segments.csv` from the sample CSVs and merge the
pupil metrics with the marker tables into `06_merged/06_all_merged.csv` (69 columns).
See [where each analysis script lives](docs/04_our_code.md).

## What this branch adds to upstream

| path | what |
|---|---|
| `code/ymtc/` | `.trk` -> CSV, the event timeline (`exportEvents`), the event-marker table, the run/timing checks, and `ymtcConfig.m` (no absolute path anywhere) |
| `docs/` | eight pages, full text in EN and ZH plus a KO one-liner per page: pipeline, column dictionary, pupil internals, our code, data quality, FAQ, reading path, roadmap |
| `tools/` | `build_readme.py` (the reference page), `build_site.py` (the static site), `check_docs.py` (the docs check) |
| `.github/workflows/pages.yml` | checks the docs, then publishes `docs/` to GitHub Pages on every push |

The column dictionary is the page to start with if you need to know what a number means:
[`docs/02_column_dictionary.md`](docs/02_column_dictionary.md).

## Quick start

Use **MATLAB R2019b or newer** for the steps below. These conversion and marker
scripts require only base MATLAB.

Start in the repository root. Put one YMTC recording, for example
`sub001_recording.trk`, in `01_raw_trk/`. Put all 20 trial-order workbooks
(`TrialOrder1Run1.xlsx` through `TrialOrder5Run4.xlsx`, covering all five orders
and four runs) in `TrialOrder-HK/`. The example configures these paths
explicitly so all inputs and outputs sit under the same project folder.

Copy `code/ymtc/ymtc_config.template.m` to `code/ymtc/ymtc_config.m`, or edit
your existing local config. Inside the function, set:

```matlab
C.root     = fileparts(fileparts(fileparts(mfilename('fullpath'))));
C.eventDir = fullfile(C.root, '03_events');
C.outDir   = fullfile(C.root, '05_markers');
C.orderDir = fullfile(C.root, 'TrialOrder-HK');
C.qcDir    = fullfile(C.root, '07_checks');
```

Then run these commands from the repository root, replacing the recording
filename and participant ID with yours:

```matlab
addpath(fullfile(pwd, 'code', 'ymtc'))
C = ymtcConfig();
trkFile = fullfile(C.root, '01_raw_trk', 'sub001_recording.trk');
trk2csv(trkFile, 'OutFolder', fullfile(C.root, '02_samples'));
exportEvents(trkFile);
T = ymtcEventTable('sub001');
```

The expected outputs are `02_samples/sub001_recording.csv`,
`03_events/sub001_events.csv`, and `05_markers/05_sub001_markers.csv`.
The marker CSV has 18 columns. See the [column dictionary](docs/02_column_dictionary.md)
for their meanings.

---

## Upstream

This is a fork of [ElioS-S/pupil-size](https://github.com/ElioS-S/pupil-size) (Kret & Sjak-Shie, 2019,
*Behavior Research Methods*), with the additions above. The original README follows.

# pupil-size
MATLAB scripts for preprocessing pupil size timeseries.

This code assumes that the user is proficient in MATLAB, with knowledge of Object
Oriented Programming and Handle classes.

The code requires the ‘Signal Processing Toolbox’ and the ‘Statistics and Machine Learning Toolbox’, and was tested with MATLAB versions 2012b, 2016a & 2017a, running on Windows 7.

## Data Models:
This repository contains a collection of Matlab classes and helper scripts that can be used for preprocessing pupil size data in an object-oriented manner.

1. **RawFileModel.m**: used to generate standardized matlab files containing raw pupil-size data and segmentation information.

2. **PupilDataModel.m**: this is the main class basic users should interact with, it holds the classes mentioned below, and its methods run the batch segment analysis and plotting functions.

3. **RawSamplesModel.m**: this class manages the raw data of a single pupil, and performs raw-data filtering to remove samples associated with noise and artifacts. The samples that remain after filtering are the *valid samples*.

4. **ValidSamplesModel.m**:  this class handles the valid samples and performs interpolation and smoothing

## Workflow:
The generalized preprocessing pipeline consists of the following steps:

1. Convert eye-tracker output to compatible matlab .mat files containing the pupil size data and metadata, as well as information about how to segments the recording into the desired sections.

2. Instantiate the PupilDataModel objects.

3. Filter the raw data by running the filterRawData() method of the PupilDataModel instances.

4. Process the valid samples and generate smooth interpolated signals by running the processValidSamples() method of the PupilDataModel instances.

5. Analyze each segment by running the analyzeSegments() method of the PupilDataModel instances.

6. Visualize the data by running the plotData() method of the PupilDataModel instances.

NOTE: the abovementioned PupilDataModel methods can be run on PupilDataModel arrays as well as PupilDataModel scalars. See Examples.

## Examples:
The /code/Examples/ folder contains two example applications:
* Dataset 1: Processing monocular pupil size data collected using SR-Research's Eyelink system.
* Dataset 2: Processing binocular pupil size data collected using E-Prime Extensions for Tobii.


## Documentation:
`docs/` holds the column dictionary (every output column: meaning, formula, unit, source)
and the pipeline notes for this fork; see [docs/README.md](docs/README.md).
