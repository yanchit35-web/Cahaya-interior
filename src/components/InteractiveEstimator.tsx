import React, { useMemo, useState } from 'react';
import type { EstimatorRateItem } from '../lib/queries';

interface Props {
  rates: EstimatorRateItem[];
  whatsappNumber?: string;
}

function formatRupiah(value: number): string {
  return new Intl.NumberFormat('id-ID', {
    style: 'currency',
    currency: 'IDR',
    maximumFractionDigits: 0,
  }).format(Math.round(value));
}

export default function InteractiveEstimator({ rates, whatsappNumber = '6281319985708' }: Props) {
  const jobTypes = useMemo(() => {
    const unique: string[] = [];
    for (const r of rates) {
      if (!unique.includes(r.jenis_pekerjaan)) unique.push(r.jenis_pekerjaan);
    }
    return unique;
  }, [rates]);

  const [selectedJob, setSelectedJob] = useState<string>(jobTypes[0] || '');
  const materialOptions = useMemo(
    () => rates.filter((r) => r.jenis_pekerjaan === selectedJob),
    [rates, selectedJob]
  );

  const [selectedRateId, setSelectedRateId] = useState<string>(materialOptions[0]?.id || '');
  const activeRate = useMemo(
    () => materialOptions.find((r) => r.id === selectedRateId) || materialOptions[0],
    [materialOptions, selectedRateId]
  );

  const [quantity, setQuantity] = useState<string>('4');
  const [errorMsg, setErrorMsg] = useState<string>('');
  const [result, setResult] = useState<{
    base: number;
    min: number;
    max: number;
    qty: number;
    rate: EstimatorRateItem;
  } | null>(null);

  const handleJobChange = (job: string) => {
    setSelectedJob(job);
    const nextOptions = rates.filter((r) => r.jenis_pekerjaan === job);
    setSelectedRateId(nextOptions[0]?.id || '');
    setResult(null);
    setErrorMsg('');
  };

  const handleCalculate = (e: React.FormEvent) => {
    e.preventDefault();
    const numQty = Number(quantity);
    if (!activeRate) {
      setErrorMsg('Silakan pilih jenis pekerjaan dan material terlebih dahulu.');
      return;
    }
    if (!Number.isFinite(numQty) || numQty <= 0 || numQty > 1000) {
      setErrorMsg('Masukkan luas atau jumlah satuan yang valid (antara 0,5 hingga 1.000).');
      setResult(null);
      return;
    }

    setErrorMsg('');
    // Rumus sesuai Bab III Skripsi: estimasi dasar = luas/jumlah satuan × tarif dasar × faktor material
    const estimasiDasar = numQty * Number(activeRate.tarif_dasar) * Number(activeRate.faktor_material);
    const estimasiMin = Math.round(estimasiDasar * 0.9);
    const estimasiMax = Math.round(estimasiDasar * 1.1);

    setResult({
      base: estimasiDasar,
      min: estimasiMin,
      max: estimasiMax,
      qty: numQty,
      rate: activeRate,
    });
  };

  const unitLabel =
    activeRate?.satuan === 'm2'
      ? 'Luas / Panjang (m² atau m¹)'
      : activeRate?.satuan === 'unit'
      ? 'Jumlah Unit'
      : 'Jumlah Paket';

  const consultUrl = result
    ? `/kontak?service=${encodeURIComponent(result.rate.jenis_pekerjaan)}&min=${result.min}&max=${result.max}&material=${encodeURIComponent(result.rate.material_label)}&qty=${result.qty}`
    : '/kontak';

  const waMessage = result
    ? encodeURIComponent(
        `Halo Cahaya Interior, saya baru mencoba Interactive Estimator:\n` +
          `• Pekerjaan: ${result.rate.jenis_pekerjaan}\n` +
          `• Material: ${result.rate.material_label}\n` +
          `• Ukuran/Jumlah: ${result.qty} ${result.rate.satuan}\n` +
          `• Estimasi Awal: ${formatRupiah(result.min)} – ${formatRupiah(result.max)}\n\n` +
          `Saya ingin konsultasi dan jadwalkan survei lokasi.`
      )
    : '';

  return (
    <div className="estimator-shell">
      <form className="contact-form estimator-form" onSubmit={handleCalculate} noValidate>
        <h3>Simulasi Estimasi Biaya</h3>
        <p>
          Hitung perkiraan biaya awal proyek interior Anda secara mandiri berdasarkan tarif aktif yang dikelola studio kami.
        </p>

        <label>
          Jenis Pekerjaan *
          <select
            value={selectedJob}
            onChange={(e) => handleJobChange(e.target.value)}
            aria-label="Jenis Pekerjaan"
          >
            {jobTypes.map((job) => (
              <option key={job} value={job}>
                {job}
              </option>
            ))}
          </select>
        </label>

        <label>
          Spesifikasi Material *
          <select
            value={activeRate?.id || ''}
            onChange={(e) => {
              setSelectedRateId(e.target.value);
              setResult(null);
            }}
            aria-label="Spesifikasi Material"
          >
            {materialOptions.map((opt) => (
              <option key={opt.id} value={opt.id}>
                {opt.material_label} ({formatRupiah(opt.tarif_dasar)}/{opt.satuan} · faktor {opt.faktor_material}x)
              </option>
            ))}
          </select>
        </label>

        <label>
          {unitLabel} *
          <input
            type="number"
            min="0.5"
            max="1000"
            step="0.5"
            value={quantity}
            onChange={(e) => setQuantity(e.target.value)}
            placeholder="Contoh: 4"
            required
          />
        </label>

        {errorMsg && (
          <div
            role="alert"
            style={{
              padding: '10px 14px',
              borderRadius: '8px',
              background: 'rgba(220, 38, 38, 0.12)',
              border: '1px solid rgba(220, 38, 38, 0.35)',
              color: '#ef4444',
              fontSize: '0.9rem',
              marginBottom: '12px',
            }}
          >
            {errorMsg}
          </div>
        )}

        <button className="pill pill-gold" type="submit" style={{ width: '100%', justifyContent: 'center' }}>
          Hitung Estimasi <i className="ri-calculator-line"></i>
        </button>
      </form>

      <div className="estimator-result-panel">
        {!result ? (
          <div className="estimator-placeholder">
            <i className="ri-ruler-2-line" style={{ fontSize: '2.2rem', color: 'var(--gold)' }}></i>
            <h4>Hasil Estimasi Awal</h4>
            <p>
              Pilih jenis pekerjaan, material, dan masukkan ukuran pada formulir di samping, lalu klik{' '}
              <strong>Hitung Estimasi</strong> untuk melihat rentang perkiraan biaya.
            </p>
          </div>
        ) : (
          <div className="estimator-output">
            <small className="eyebrow"><span></span> PERKIRAAN BIAYA AWAL</small>
            <h3 style={{ fontSize: '1.75rem', margin: '8px 0 4px', color: 'var(--gold)' }}>
              {formatRupiah(result.min)} – {formatRupiah(result.max)}
            </h3>
            <p style={{ fontSize: '0.92rem', opacity: 0.85, marginBottom: '16px' }}>
              Estimasi dasar: <strong>{formatRupiah(result.base)}</strong> ({result.qty} {result.rate.satuan} ×{' '}
              {formatRupiah(result.rate.tarif_dasar)} × faktor {result.rate.faktor_material})
            </p>

            <div
              style={{
                padding: '12px 14px',
                borderRadius: '10px',
                background: 'rgba(201, 169, 110, 0.1)',
                border: '1px solid rgba(201, 169, 110, 0.3)',
                fontSize: '0.88rem',
                lineHeight: 1.6,
                marginBottom: '18px',
              }}
            >
              <strong>Catatan:</strong> Hasil di atas merupakan simulasi awal (±10%). Biaya akhir ditentukan setelah
              survei lokasi, pengukuran presisi, dan kesepakatan spesifikasi material serta aksesoris.
            </div>

            <div style={{ display: 'flex', flexWrap: 'wrap', gap: '10px' }}>
              <a className="pill pill-gold" href={consultUrl}>
                Ajukan Konsultasi dengan Estimasi Ini <i className="ri-arrow-right-line"></i>
              </a>
              <a
                className="pill pill-outline"
                href={`https://wa.me/${whatsappNumber}?text=${waMessage}`}
                target="_blank"
                rel="noopener noreferrer"
              >
                Tanya via WhatsApp <i className="ri-whatsapp-line"></i>
              </a>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
