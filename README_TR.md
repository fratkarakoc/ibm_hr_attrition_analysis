# IBM HR Attrition Analizi

[IBM HR Analytics Employee Attrition & Performance veri seti](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset) üzerinde, kendi tasarımım olan normalize bir **PostgreSQL** şeması, manuel DDL'yle yapılan bulk load ve SQL ağırlıklı bir analiz katmanıyla (CTE, window function, subquery) kurulan SQL odaklı bir portföy projesi. SQL katmanının üzerinde, ikincil/tamamlayıcı bir görünüm olarak bir **Power BI** dashboard'u yer alıyor.

Analizin ana sorusu: hangi çalışan segmentlerinde attrition (işten ayrılma) riski daha yüksek, bunu ne belirliyor? SQL tarafındaki çalışmayı yönlendiren iki alt soru var: (1) ücret bandı ile attrition arasında sistematik bir ilişki var mı, (2) kıdemin/yaşam döngüsünün hangi noktasında attrition riski zirve yapıyor?

> 📄 Bulgular ve dashboard görselleriyle birlikte tam analiz anlatısı için **[REPORT_TR.pdf](./REPORT_TR.pdf)** dosyasına bakabilirsiniz.
> Bu README, teknik uygulamaya odaklanır — şema, veri yükleme ve sorgu tasarımı.

---

## Proje Yapısı

```
├── data/
│   └── raw/                              # Ham IBM HR CSV dosyası (izlenmiyor, bkz. .gitignore)
├── sql/
│   ├── 01_schema.sql                     # Staging tablosu + normalize şema DDL'i
│   ├── 02_load.sql                       # CSV -> staging bulk load, staging -> normalize tablolar
│   ├── 03_data_quality.sql               # Satır sayısı doğrulaması, null/duplicate/aralık kontrolleri
│   ├── 04_queries.sql                    # Keşifçi + ileri düzey analiz sorguları
│   └── 05_bi_view.sql                    # vw_employee_attrition_risk (Power BI veri kaynağı)
├── dashboard/
│   ├── attrition_risk_overview.pbix      # Power BI rapor dosyası
│   ├── attrition_risk_overview.pdf       # PDF olarak export edilmiş hali
│   └── screenshots/                      # Raporda kullanılan tekil panel görselleri
├── .gitignore
├── README.md
├── README_TR.md
└── REPORT_TR.pdf                         # Dashboard görselleriyle birlikte anlatı raporu
```

## Kullanılan Teknolojiler

- **Veritabanı:** PostgreSQL
- **İstemci:** pgAdmin
- **BI:** Power BI Desktop (ikincil/tamamlayıcı katman, bkz. İş Akışı bölümü, 7. adım)
- **Versiyon kontrol:** Git / GitHub

## Şema Tasarımı

Proje, ham CSV'yi doğrudan analiz etmek yerine sıfırdan tasarlanmış normalize bir şema kullanıyor — amaç sadece sorgu yazmak değil, bilinçli şema tasarımı ve manuel DDL pratiği yapmaktı.

- `staging_hr_raw` — ham CSV ile sütun sütun birebir eşleşen, yalnızca bulk load için kullanılan düz bir staging tablosu.
- `departments(department_id PK, department_name UNIQUE)` ve `job_roles(job_role_id PK, job_role_name UNIQUE)` — ham `department` / `job_role` metin sütunlarından çıkarılan küçük lookup tabloları.
- `employees(employee_number PK, department_id FK, job_role_id FK, ...)` — çalışan başına bir satır, kaynağın kendi `EmployeeNumber` değeri natural primary key olarak kullanılıyor.
- `satisfaction_scores(employee_number PK/FK, ...)` — anket tarzı skorlanmış öznitelikler (satisfaction, involvement, performance rating vb.) ayrı bir tabloya çıkarıldı.

İki bilinçli sadeleştirme:
- `employee_count`, `over_18` ve `standard_hours` normalize şemaya **alınmadı** — üçü de 1.470 satırın tamamında tek bir sabit değer taşıyor (`03_data_quality.sql`'de doğrulandı), dolayısıyla hiçbir bilgi taşımıyorlar.
- Binary kategorikler (`attrition`, `gender`, `over_time`) ayrı lookup tablolara çıkarılmadı, `employees` üzerinde düz sütun olarak tutuldu — sadece iki olası değerleri olduğu için ayrı bir tablo bir şey katmıyor.

## İş Akışı

1. Ham veri setinin `data/raw/` klasörüne indirilmesi (izlenmiyor, bkz. `.gitignore`)
2. `sql/01_schema.sql` — `staging_hr_raw` ve normalize şemanın (`departments`, `job_roles`, `employees`, `satisfaction_scores`) oluşturulması
3. `sql/02_load.sql` — `\copy` ile CSV'nin `staging_hr_raw`'a yüklenmesi, ardından `INSERT INTO ... SELECT` ile normalize tablolara aktarılması (lookup tabloları için `DISTINCT`, `employees` için foreign key'leri çözmek üzere `staging_hr_raw`'a geri `JOIN`). Not: `\copy`, açık bir sütun listesi verilmediğinde CSV sütunlarını tabloyla **isme göre değil, sıraya göre** eşleştirir — başlık satırı yalnızca atlanır, eşleştirme için kullanılmaz — bu yüzden `staging_hr_raw`'ın sütun sırası ham CSV'nin sütun sırasıyla birebir uyuşmak zorunda.
4. `sql/03_data_quality.sql` — staging ile normalize tablolar arasında satır sayısı doğrulaması, duplicate `employee_number` kontrolü, tüm sütunlarda null kontrolü, kategorik ve skorlanmış sütunlarda distinct-değer/aralık kontrolleri
5. `sql/04_queries.sql` — keşifçi ve ileri düzey analiz sorguları: departman/rol/overtime bazlı attrition oranı, CTE + `CASE` ile bantlama (yaş ve kıdem grupları), `NTILE(4)` ile maaş çeyreklikleri, departman/rol profil tabloları (bir skaler subquery dahil), çok faktörlü risk skorlaması için çok adımlı bir CTE zinciri ve hâlâ çalışan yüksek riskli çalışanlar için bir izleme listesi sorgusu
6. `sql/05_bi_view.sql` — `vw_employee_attrition_risk`, `04_queries.sql`'deki risk skorlama CTE zincirini Power BI için sabit bir veri kaynağı olarak saran bir view
7. `dashboard/` — view'ın üzerine kurulu bir Power BI raporu

## Kurulum & Tekrarlanabilirlik

1. Repoyu klonlayın
2. [Veri setini](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset) indirip CSV dosyasını `data/raw/` klasörüne yerleştirin
3. Bir PostgreSQL veritabanı oluşturun (örn. pgAdmin ile)
4. `sql/01_schema.sql`'i veritabanınıza karşı çalıştırın
5. `sql/02_load.sql`'i çalıştırın — `\copy` komutunun yolu sunucuya göre değil, komutu çalıştırdığınız yere (`psql`/pgAdmin sorgu aracının çalışma dizini) göre değerlendirilir, çalışma dizininiz farklıysa onu buna göre güncelleyin
6. Yüklemeyi doğrulamak için `sql/03_data_quality.sql`'i çalıştırın
7. Analiz sorguları için `sql/04_queries.sql`'i çalıştırın
8. View'ı oluşturmak için `sql/05_bi_view.sql`'i çalıştırın, ardından isterseniz `dashboard/attrition_risk_overview.pbix` dosyasını Power BI Desktop'ta açıp aynı veritabanına bağlayın

## SQL Teknikleri

- **Window function:** `NTILE(4)`, çalışanları hem bağımsız bir kırılım olarak hem de risk skorunun bir girdisi olarak maaş çeyreklerine ayırıyor.
- **CTE:** sürekli değişkenler (yaş, kıdem) CTE + `CASE WHEN` ile bantlanıyor; risk skoru çok adımlı bir CTE zinciri (`main → flag → score → label`) olarak kuruluyor, her adım sorguyu okunur tutmak için tek bir dönüşüm yapıyor.
- **Subquery:** rol bazlı profil sorgusuna, her rolün kendi ortalamasının yanında sabit bir şirket geneli referans sütunu olarak korelasyonsuz bir skaler subquery — `(SELECT AVG(monthly_income) FROM employees)` — eklendi.

## Risk Skorlama Metodolojisi

Üç binary flag tek bir `risk_score`'da (0-3) birleştiriliyor: `over_time = 'Yes'`, `years_at_company < 3` ve en düşük maaş çeyreğinde olmak (`NTILE(4) = 1`). Skor `No / Low / Medium / High Risk` olarak etiketleniyor.

Bazı değişkenler tek tek test edildi ama bilinçli olarak skora dahil edilmedi:
- `job_satisfaction`, `work_life_balance` ve `job_involvement` — yapısal/objektif değil, kendi bildirimine dayalı (öznel) anket ölçümleri. `job_involvement`, üçü arasında attrition ile en temiz/monoton ilişkiyi gösterdi, ama yine de kavramsal gerekçeyle dışarıda bırakıldı: overtime, kıdem veya maaş gibi somut/yapısal bir değişken değil.
- `num_companies_worked` — attrition ile tutarlı bir yönsel ilişki göstermedi.

`gender`, `marital_status` ve `education_field` hiç incelenmedi — projenin iki alt sorusunun kapsamı dışında kaldılar.

## Veri Kalitesi Notları

- Yükleme sonrası tüm tablolarda satır sayıları birbirini doğruluyor (`staging_hr_raw` vs. `departments` / `job_roles` / `employees` / `satisfaction_scores`)
- Duplicate `employee_number` değeri yok, beklenmedik null değer yok
- `performance_rating` bu veri setinde yalnızca 3 ve 4 değerlerini alıyor — 1, 2 ve 5 hiç görünmüyor. Bu, IBM'in bu sentetik veri setinin bilinen bir özelliği, yükleme hatası değil.

## Sınırlamalar

- Veri seti sentetik, tek şirketlik bir anlık görüntü ve zaman boyutu içermiyor — attrition burada zaman içinde gözlemlenen bir şey değil, bir durum flag'i, dolayısıyla trend veya mevsimsellik analizi mümkün değil.
- `performance_rating`'in kısıtlı değer aralığı (yukarıya bkz.) performansla ilişkili attrition hakkında söylenebilecekleri sınırlıyor.
- Agregasyon seviyesi önemli: rol bazında görünen bazı örüntüler departman bazında kayboluyor, ya da tam tersi — somut bir örnek için rapora bakabilirsiniz. Analiz bu nedenle bilinçli olarak birden fazla granülerlik seviyesinde çalışıyor.
