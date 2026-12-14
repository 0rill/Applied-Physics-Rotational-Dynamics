# Applied Physics: Rotational Dynamics

Analisis dinamika rotasi nonlinear dan estimasi torsi gangguan pada motor pengaduk industri berbasis encoder virtual dan pengendalian kecepatan tertanam.

## Isi repository

- [`Paper Dinamika Rotasi/Paper_Dinamika_Rotasi_Rapi.pdf`](Paper%20Dinamika%20Rotasi/Paper_Dinamika_Rotasi_Rapi.pdf): paper IEEE final.
- [`Paper Dinamika Rotasi/Paper_Dinamika_Rotasi_Rapi_Overleaf.zip`](Paper%20Dinamika%20Rotasi/Paper_Dinamika_Rotasi_Rapi_Overleaf.zip): proyek Overleaf siap diunggah.
- `main.tex`: naskah LaTeX.
- `Simulasi Grafik/`: 14 grafik GNUplot PDF dan 4 tangkapan layar Wokwi.
- `data/`: CSV Python dan Wokwi, parameter sweep, hasil validasi, skrip validasi dan GNUplot.
- `reproducibility/`: model Python, sketch Arduino, diagram Wokwi dan library LCD.

## Reproduksi simulasi

Python 3 dan NumPy diperlukan untuk simulasi model:

```bash
python -m pip install numpy
python reproducibility/simulate.py
```

Keluaran simulasi baru disimpan dalam `results/` agar data penelitian asli tetap terpisah. Untuk menghitung ulang validasi dari dataset asli:

```bash
cd data
python validasi.py
```

Untuk GNUplot, dari folder `data/`, buat folder `grafik/` lalu jalankan `gnuplot plots.gp`. Buka Wokwi Arduino Uno dan gunakan `sketch.ino`, `diagram.json` dan `libraries.txt` pada folder `reproducibility/`. Gunakan mode AUTO untuk reproduksi skenario 16 detik. Untuk kompilasi LaTeX, unggah ZIP Overleaf dari folder `Paper Dinamika Rotasi/` atau kompilasi `main.tex` dengan pdfLaTeX dari direktori utama repository.

## Hasil utama

Validasi menggunakan 801 sampel. Pada interval gangguan 6–11 detik, penambahan disturbance observer menurunkan RMSE kecepatan encoder sekitar 54,85% pada Python dan 54,84% pada Wokwi. Hasil ini merupakan validasi numerik lintas platform, bukan pengujian motor fisik.

Repository sebaiknya tetap private karena naskah memuat identitas akademik penulis.
