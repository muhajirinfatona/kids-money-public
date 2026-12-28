import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const APK_DOWNLOAD_URL =
  'https://github.com/muhajirinfatona/kids-money-public/releases/download/latest/KidsMoney.apk';

const DEFAULT_PARENT_PIN = '1234';

const CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

function generateActivationCode(): string {
  const bytes = new Uint8Array(8);
  crypto.getRandomValues(bytes);
  const chars = Array.from(bytes, (b) => CODE_ALPHABET[b % CODE_ALPHABET.length]);
  return `KM-${chars.slice(0, 4).join('')}-${chars.slice(4, 8).join('')}`;
}

function extractCustomerInfo(payload: Record<string, unknown>): {
  email: string | null;
  phone: string | null;
  name: string;
  refId: string | null;
  event: string;
} {
  const data = (payload.data ?? {}) as Record<string, unknown>;
  const msgData = (data.message_data ?? {}) as Record<string, unknown>;
  const customer =
    (msgData.customer ?? data.customer ?? payload.customer ?? {}) as Record<
      string,
      unknown
    >;

  const rawEmail =
    customer.email ??
    msgData.customer_email ??
    data.email ??
    payload.email ??
    null;

  const rawPhone =
    customer.phone ??
    customer.whatsapp ??
    msgData.customer_phone ??
    data.phone ??
    payload.phone ??
    null;

  const rawName =
    customer.name ??
    msgData.customer_name ??
    data.name ??
    payload.name ??
    'Orang Tua';

  const rawRef =
    msgData.refId ??
    msgData.ref_id ??
    data.ref_id ??
    data.id ??
    payload.ref_id ??
    null;

  const event = String(payload.event ?? data.event ?? 'payment.received');

  const cleanPhone =
    typeof rawPhone === 'string'
      ? rawPhone.replace(/[^\d+]/g, '').trim()
      : '';

  return {
    email: typeof rawEmail === 'string' && rawEmail.includes('@')
      ? rawEmail.trim().toLowerCase()
      : null,
    phone: cleanPhone.length >= 8 ? cleanPhone : null,
    name: typeof rawName === 'string' && rawName.trim().length > 0
      ? rawName.trim()
      : 'Orang Tua',
    refId: rawRef != null ? String(rawRef).trim() : null,
    event,
  };
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response(null, { status: 204 });
  }
  if (req.method !== 'POST') {
    return Response.json({ error: 'Method not allowed' }, { status: 405 });
  }

  try {
    const payload = (await req.json()) as Record<string, unknown>;
    const { email, phone, name, refId, event } = extractCustomerInfo(payload);

    // Abaikan event non-pembayaran jika Lynk.id mengirim status lain.
    const status = String(
      (payload.data as Record<string, unknown> | undefined)?.status ??
        payload.status ??
        'SUCCESS',
    ).toUpperCase();
    if (
      event.toLowerCase().includes('fail') ||
      event.toLowerCase().includes('expire') ||
      status === 'FAILED' ||
      status === 'EXPIRED'
    ) {
      return Response.json({ ok: true, ignored: true, reason: 'non-success' });
    }

    if (!email) {
      return Response.json(
        { error: 'Email pembeli tidak ditemukan di payload webhook.' },
        { status: 400 },
      );
    }

    const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
    const supabase = createClient(supabaseUrl, serviceRoleKey);

    let code: string | null = null;

    // Idempotency: jika refId yang sama sudah punya kode, pakai kode tersebut.
    if (refId) {
      const { data: existing } = await supabase
        .from('activation_codes')
        .select('code')
        .ilike('notes', `%ref:${refId}%`)
        .limit(1)
        .maybeSingle();
      if (existing?.code) {
        code = existing.code;
      }
    }

    if (!code) {
      for (let attempt = 0; attempt < 5; attempt++) {
        const candidate = generateActivationCode();
        const notes = refId
          ? `Lynk.id | ${name} (${email}) | ref:${refId}`
          : `Lynk.id | ${name} (${email})`;
        const { error: insertErr } = await supabase
          .from('activation_codes')
          .insert({ code: candidate, notes });
        if (!insertErr) {
          code = candidate;
          break;
        }
      }
    }

    if (!code) {
      return Response.json(
        { error: 'Gagal membuat kode aktivasi unik.' },
        { status: 500 },
      );
    }

    const gmailScriptUrl = Deno.env.get('GMAIL_SCRIPT_URL') ?? '';
    const resendApiKey = Deno.env.get('RESEND_API_KEY') ?? '';
    const fromEmail =
      Deno.env.get('SENDER_EMAIL') ?? 'Kids Money <onboarding@resend.dev>';

    if (!gmailScriptUrl && !resendApiKey) {
      return Response.json({
        ok: true,
        code,
        email,
        emailSent: false,
        warning:
          'GMAIL_SCRIPT_URL atau RESEND_API_KEY belum diatur di Supabase Secrets.',
      });
    }

    const subject = 'Kode Aktivasi & Link Download Kids Money Anda';
    const html = `
      <div style="font-family: Inter, Arial, sans-serif; max-width: 520px; margin: 0 auto; padding: 24px; color: #121718; background: #F3F5F7; border-radius: 16px;">
        <div style="background: #FFFFFF; padding: 24px; border-radius: 16px; border: 1px solid #E7EBEE;">
          <h2 style="margin: 0 0 8px; color: #1073F5;">Selamat Datang di Kids Money!</h2>
          <p style="margin: 0 0 16px; color: #475569; font-size: 14px; line-height: 1.5;">
            Halo <strong>${name}</strong>, terima kasih telah membeli aplikasi <strong>Kids Money</strong>. Berikut Kode Aktivasi Keluarga Anda (1 kode berlaku untuk 1 akun keluarga):
          </p>
          <div style="background: #D5E7FE; border: 1px solid #93C5FD; border-radius: 12px; padding: 16px; text-align: center; margin-bottom: 12px;">
            <div style="font-size: 12px; color: #1073F5; font-weight: 600; margin-bottom: 4px;">KODE AKTIVASI KELUARGA</div>
            <div style="font-size: 24px; font-weight: 700; letter-spacing: 2px; color: #121718;">${code}</div>
          </div>
          <div style="background: #F3F5F7; border: 1px solid #E7EBEE; border-radius: 12px; padding: 12px 16px; text-align: center; margin-bottom: 20px;">
            <div style="font-size: 12px; color: #475569; font-weight: 600; margin-bottom: 4px;">PIN MODE ORANG TUA (DEFAULT)</div>
            <div style="font-size: 20px; font-weight: 700; letter-spacing: 4px; color: #121718;">${DEFAULT_PARENT_PIN}</div>
            <div style="font-size: 11px; color: #64748B; margin-top: 4px;">Dapat diubah nanti melalui menu Profil di dalam aplikasi</div>
          </div>
          <p style="margin: 0 0 12px; font-size: 14px; font-weight: 600;">Langkah Mulai:</p>
          <ol style="margin: 0 0 20px; padding-left: 18px; color: #475569; font-size: 14px; line-height: 1.6;">
            <li>Unduh & pasang file <strong>KidsMoney.apk</strong> melalui tombol di bawah.</li>
            <li>Buka aplikasi lalu pilih tab <strong>Daftar</strong>.</li>
            <li>Masukkan <strong>Kode Aktivasi</strong> di atas bersama email & kata sandi Anda.</li>
            <li>Gunakan <strong>PIN ${DEFAULT_PARENT_PIN}</strong> untuk masuk ke <strong>Mode Orang Tua</strong>.</li>
          </ol>
          <a href="${APK_DOWNLOAD_URL}" style="display: block; text-align: center; background: #1073F5; color: #FFFFFF; text-decoration: none; font-weight: 600; padding: 14px 20px; border-radius: 12px; font-size: 14px;">
            Download KidsMoney.apk
          </a>
        </div>
      </div>
    `;

    const fonnteToken = Deno.env.get('FONNTE_TOKEN') ?? '';
    let whatsappSent = false;
    let whatsappError: string | null = null;

    const sendWhatsApp = async () => {
      if (!fonnteToken || !phone) return;
      try {
        const waMsg =
          `Halo *${name}*, terima kasih telah membeli aplikasi *Kids Money*!\n\n` +
          `*Kode Aktivasi Keluarga Anda:*\n*${code}*\n_(1 kode berlaku untuk 1 akun keluarga)_\n\n` +
          `*PIN Mode Orang Tua (Default):*\n*${DEFAULT_PARENT_PIN}*\n_(Bisa diubah di menu Profil)_\n\n` +
          `*Cara Mulai:*\n` +
          `1. Download & install *KidsMoney.apk*:\n${APK_DOWNLOAD_URL}\n` +
          `2. Buka aplikasi lalu pilih tab *Daftar*.\n` +
          `3. Masukkan kode aktivasi di atas bersama email & kata sandi Anda.\n` +
          `4. Gunakan PIN *${DEFAULT_PARENT_PIN}* untuk masuk ke Mode Orang Tua.`;
        const waRes = await fetch('https://api.fonnte.com/send', {
          method: 'POST',
          headers: {
            Authorization: fonnteToken,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            target: phone,
            countryCode: '62',
            message: waMsg,
          }),
        });
        if (waRes.ok) {
          whatsappSent = true;
        } else {
          whatsappError = await waRes.text();
        }
      } catch (e) {
        whatsappError = e instanceof Error ? e.message : String(e);
      }
    };

    if (gmailScriptUrl) {
      const gmailRes = await fetch(gmailScriptUrl, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ to: email, subject, html }),
      });
      const gmailText = await gmailRes.text();
      await sendWhatsApp();
      if (!gmailRes.ok) {
        return Response.json(
          {
            ok: false,
            code,
            email,
            whatsappSent,
            error: 'Gagal mengirim email via Gmail Script',
            detail: gmailText,
          },
          { status: 502 },
        );
      }
      return Response.json({
        ok: true,
        code,
        email,
        emailSent: true,
        provider: 'gmail',
        whatsappSent,
        ...(whatsappError ? { whatsappError } : {}),
      });
    }

    const mailRes = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${resendApiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        from: fromEmail,
        to: [email],
        subject,
        html,
      }),
    });

    const mailBody = await mailRes.json();
    await sendWhatsApp();
    if (!mailRes.ok) {
      return Response.json(
        { ok: false, code, email, whatsappSent, error: 'Gagal mengirim email', detail: mailBody },
        { status: 502 },
      );
    }

    return Response.json({
      ok: true,
      code,
      email,
      emailSent: true,
      whatsappSent,
      messageId: mailBody.id ?? null,
      ...(whatsappError ? { whatsappError } : {}),
    });
  } catch (err) {
    return Response.json(
      { error: err instanceof Error ? err.message : String(err) },
      { status: 500 },
    );
  }
});
