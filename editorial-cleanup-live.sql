-- Live editorial + SEO cleanup
BEGIN;

-- Archive weak / occasion / junk
UPDATE content_items SET status = 'ARCHIVED', "updatedAt" = NOW()
WHERE locale = 'fa' AND status <> 'ARCHIVED'
  AND (
    slug IN (
      'asia-iq-ranking-2026',
      'essay-elite-governance',
      'report-digital-membership-trust',
      'report-provincial-network-1405',
      'policy-brief-talent',
      'call-for-committees',
      'quantum-laser-ai-priority-1404',
      'young-scientists-festival-quantum-ai-support',
      'sharif-faculty-national-research-festival-1405'
    )
    OR slug LIKE 'msg-1405-%'
    OR slug LIKE '%-placeholder-%'
    OR title IN ('مطلب', 'مقاله', 'گزارش')
  );

-- Free preferred slugs held by thin placeholders, then rename sheet-news rows
UPDATE content_items
SET
  slug = slug || '-placeholder-' || left(replace(id::text, '-', ''), 8),
  status = 'ARCHIVED',
  "updatedAt" = NOW()
WHERE locale = 'fa'
  AND slug IN (
    'ai-robot-inspection-lng-facilities',
    'ai-oil-gas-value-pilot-to-scale',
    'smart-fiber-optic-pipeline-well-monitoring',
    'autonomous-well-control-ai',
    'digital-twin-oil-gas-operations',
    'digital-twin-ai-production-optimization',
    'ai-exploration-reservoir-identification',
    'repurposing-wells-geothermal-energy',
    'ccus-carbon-capture-storage-outlook'
  )
  AND (
    title IN ('مطلب', 'مقاله', 'گزارش')
    OR length(coalesce(body, '')) < 120
  );

UPDATE content_items SET slug = 'ai-robot-inspection-lng-facilities', "updatedAt" = NOW()
WHERE slug = 'sheet-news-8cf066c4' AND locale = 'fa'
  AND NOT EXISTS (SELECT 1 FROM content_items c2 WHERE c2.slug = 'ai-robot-inspection-lng-facilities' AND c2.locale = 'fa');

UPDATE content_items SET slug = 'ai-oil-gas-value-pilot-to-scale', "updatedAt" = NOW()
WHERE slug = 'sheet-news-5ce35e07' AND locale = 'fa'
  AND NOT EXISTS (SELECT 1 FROM content_items c2 WHERE c2.slug = 'ai-oil-gas-value-pilot-to-scale' AND c2.locale = 'fa');

UPDATE content_items SET slug = 'smart-fiber-optic-pipeline-well-monitoring', "updatedAt" = NOW()
WHERE slug = 'sheet-news-9af49f2d' AND locale = 'fa'
  AND NOT EXISTS (SELECT 1 FROM content_items c2 WHERE c2.slug = 'smart-fiber-optic-pipeline-well-monitoring' AND c2.locale = 'fa');

UPDATE content_items SET slug = 'autonomous-well-control-ai', "updatedAt" = NOW()
WHERE slug = 'sheet-news-d8bee820' AND locale = 'fa'
  AND NOT EXISTS (SELECT 1 FROM content_items c2 WHERE c2.slug = 'autonomous-well-control-ai' AND c2.locale = 'fa');

UPDATE content_items SET slug = 'digital-twin-oil-gas-operations', "updatedAt" = NOW()
WHERE slug = 'sheet-news-373217e0' AND locale = 'fa'
  AND NOT EXISTS (SELECT 1 FROM content_items c2 WHERE c2.slug = 'digital-twin-oil-gas-operations' AND c2.locale = 'fa');

UPDATE content_items SET slug = 'digital-twin-ai-production-optimization', "updatedAt" = NOW()
WHERE slug = 'sheet-news-fdcef2f5' AND locale = 'fa'
  AND NOT EXISTS (SELECT 1 FROM content_items c2 WHERE c2.slug = 'digital-twin-ai-production-optimization' AND c2.locale = 'fa');

UPDATE content_items SET slug = 'ai-exploration-reservoir-identification', "updatedAt" = NOW()
WHERE slug = 'sheet-news-d2ee0642' AND locale = 'fa'
  AND NOT EXISTS (SELECT 1 FROM content_items c2 WHERE c2.slug = 'ai-exploration-reservoir-identification' AND c2.locale = 'fa');

UPDATE content_items SET slug = 'repurposing-wells-geothermal-energy', "updatedAt" = NOW()
WHERE slug = 'sheet-news-0b1db009' AND locale = 'fa'
  AND NOT EXISTS (SELECT 1 FROM content_items c2 WHERE c2.slug = 'repurposing-wells-geothermal-energy' AND c2.locale = 'fa');

UPDATE content_items SET slug = 'ccus-carbon-capture-storage-outlook', "updatedAt" = NOW()
WHERE slug LIKE 'sheet-ccus-%' AND locale = 'fa'
  AND NOT EXISTS (SELECT 1 FROM content_items c2 WHERE c2.slug = 'ccus-carbon-capture-storage-outlook' AND c2.locale = 'fa');

-- Leftover sheet-* duplicates → archive
UPDATE content_items SET status = 'ARCHIVED', "updatedAt" = NOW()
WHERE locale = 'fa' AND status <> 'ARCHIVED'
  AND (slug LIKE 'sheet-news-%' OR slug LIKE 'sheet-ccus-%');

-- Kazakhstan rewrite
UPDATE content_items SET
  status = 'PUBLISHED',
  title = 'هوش مصنوعی فیزیکی در قزاقستان؛ درس‌هایی برای ایران',
  excerpt = 'از ربات‌های پایش خط لوله تا شهر داده‌محور و مراکز پردازشی؛ تجربه قزاقستان نشان می‌دهد هوش مصنوعی وقتی به مسئله واقعی صنعت وصل شود، ارزش می‌سازد.',
  body = $kz$قزاقستان در سال‌های اخیر یکی از جاه‌طلبانه‌ترین برنامه‌های منطقه‌ای برای «هوش مصنوعی فیزیکی» را پیش برده است؛ مسیری که برای ایران—به‌ویژه در صنایع نفت، گاز و زیرساخت‌های سنگین—درس‌های سیاستی و فناورانه دارد.

شرکت QAZBOT Technologies نرم‌افزار ربات‌های ساخت چین را برای نیازهای بومی شخصی‌سازی می‌کند؛ از جمله شناسایی خوردگی در خطوط لوله. در کشوری نفت‌خیز، همین کاربرد نشان می‌دهد هوش مصنوعی وقتی به حسگر، ربات و عملیات میدانی وصل شود، از شعار به ابزار ایمنی و بهره‌وری تبدیل می‌شود. بررسی استفاده از ربات‌های چهارپا برای نشت‌یابی در معادن نیز در همین راستاست.

به گزارش اکونومیست، مؤسسه سیستم‌های هوشمند دانشگاه نظربایف مدل زبانی بزرگی توسعه داده و در حال اتصال آن به ربات‌های QAZBOT است تا فرمان‌های زبان قزاقی را اجرا کنند. هم‌زمان، حمایت انویدیا از زیرساخت پردازشی و پروژهٔ دره مراکز داده—با افق ظرفیت گیگاواتی تا ۲۰۲۹—پایه سخت‌افزاری این برنامه را تأمین می‌کند. برق نسبتاً ارزان و کابل فیبر نوری زیر دریای خزر نیز به‌عنوان مزیت رقابتی مطرح شده‌اند.

قزاقستان با پرهیز از قطب‌بندی سخت ژئوپلیتیکی، به ابتکارات زنجیره تأمین هر دو سوی رقابت جهانی پیوسته و هدف آموزش یک میلیون نفر تا ۲۰۲۹ را اعلام کرده است. خدمات دولت الکترونیک اپلیکیشن‌محور، شهر آلاتائو با همزاد دیجیتال از روز نخست، و حتی استفاده آزمایشی از هوش مصنوعی در تحلیل صندوق ثروت ملی، تصویر یک دولت داده‌محور را تکمیل می‌کنند. منتقدان نبود کنترل و توازن کافی را هشدار می‌دهند؛ با این حال جهت حرکت روشن است: هوش مصنوعی به‌عنوان زیرساخت توسعه، نه پروژه نمایشی.

برای شبکه نخبگان ایران، پیام این تجربه خلاصه می‌شود در سه نکته: اتصال AI به مسئله واقعی صنعت، سرمایه‌گذاری هم‌زمان روی داده و مهارت انسانی، و پرهیز از جزیره‌ای ماندن آزمایش‌ها. بدون بازار واقعی و حکمرانی داده، سیاست‌گذاری به‌تنهایی به اقتدار فناورانه منجر نمی‌شود.

— بازنشر تحلیلی با تلخیص از گزارش فاطمه لطفی / روزنامه سفر میمنت$kz$,
  "sourceName" = 'فاطمه لطفی / روزنامه سفر میمنت — تلخیص مجمع نخبگان ایران',
  category = 'هوش مصنوعی',
  "updatedAt" = NOW()
WHERE slug = 'kazakhstan-physical-ai-pioneer' AND locale = 'fa';

UPDATE content_items SET
  excerpt = 'پژوهشگران دانشکدگان فنی دانشگاه تهران روشی ارائه کردند که در نتایج آزمایشگاهی، مصرف توان، زمان پردازش و فضای سخت‌افزار هوش مصنوعی را به‌طور چشمگیر کاهش می‌دهد.',
  body = CASE
    WHEN body LIKE '%شرایط آزمایشگاهی%' THEN body
    ELSE body || E'\n\nتوضیح: ارقام اعلام‌شده مربوط به نتایج پژوهش در شرایط آزمایشگاهی و طبق اعلام دانشگاه تهران است و نباید بدون ارزیابی مستقل به مقیاس صنعتی تعمیم داده شود.'
  END,
  title = 'کاهش ۸۰ درصدی مصرف توان سخت‌افزار هوش مصنوعی',
  "updatedAt" = NOW()
WHERE slug = 'ai-hardware-power-ut-2026' AND locale = 'fa';

UPDATE content_items SET
  title = 'بیانیه مجمع: بورد متخصص، راهبردمحور و آینده‌نگر است',
  "updatedAt" = NOW()
WHERE slug = 'oil-minister-specialist-approach-bord' AND locale = 'fa';

-- SEO title trims
UPDATE content_items SET title = 'تسهیلات ویژه نخبگان در رشته‌های اولویت‌دار', "updatedAt" = NOW()
WHERE slug = 'priority-fields-elite-benefits-1405-06' AND locale = 'fa';
UPDATE content_items SET title = 'فروش ۲۴ همتی پارک علم و فناوری دانشگاه تهران', "updatedAt" = NOW()
WHERE slug = 'ut-tech-park-24hmt-infrastructure-1405' AND locale = 'fa';
UPDATE content_items SET title = 'پزشکی دقیق سرطان با هوش مصنوعی چندوجهی', "updatedAt" = NOW()
WHERE slug = 'precision-oncology-multimodal-ai' AND locale = 'fa';
UPDATE content_items SET title = 'جذب و ذخیره‌سازی کربن (CCUS)؛ از پایلوت تا مقیاس', "updatedAt" = NOW()
WHERE slug = 'ccus-carbon-capture-storage-outlook' AND locale = 'fa';

-- Prefer first-party OG covers (null out external hosts → app falls back)
UPDATE content_items SET "coverUrl" = '/media/covers/featured.jpg', "updatedAt" = NOW()
WHERE locale = 'fa' AND status = 'PUBLISHED'
  AND "coverUrl" LIKE 'http%'
  AND "coverUrl" NOT LIKE '%nokhbehganiran.ir%';

COMMIT;

SELECT status, count(*) FROM content_items WHERE locale = 'fa' GROUP BY 1 ORDER BY 1;
SELECT count(*) AS sheet_still_published FROM content_items
WHERE status = 'PUBLISHED' AND (slug LIKE 'sheet-%' OR title IN ('مطلب','مقاله'));
