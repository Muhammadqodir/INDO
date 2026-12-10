<?php

namespace Database\Seeders;

use App\Enums\CostType;
use App\Enums\FileCategory;
use App\Enums\PaymentMethod;
use App\Enums\PaymentStatus;
use App\Enums\ProjectStatus;
use App\Enums\ProjectType;
use App\Enums\UserRole;
use App\Models\Project;
use App\Models\User;
use App\Services\EstimateService;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Storage;
use RuntimeException;

/**
 * Demo data from the approved design (project "Qibray hovli uyi", client
 * Aziz, manager Dilshod Saidov). Local/staging only:
 *   php artisan db:seed --class=DemoSeeder
 * Demo accounts use DEMO_PASSWORD (default "parolparol").
 */
class DemoSeeder extends Seeder
{
    public function run(EstimateService $estimates): void
    {
        if (app()->isProduction()) {
            throw new RuntimeException('DemoSeeder is not for production.');
        }
        $password = env('DEMO_PASSWORD', 'parolparol');
        $user = fn (string $login, string $name, string $phone, UserRole $role) => User::query()->updateOrCreate(
            ['login' => $login],
            ['name' => $name, 'phone' => $phone, 'role' => $role, 'password' => $password, 'is_active' => true],
        );

        $dilshod = $user('dilshod', 'Dilshod Saidov', '+998 90 555 12 12', UserRole::Manager);
        $user('sevara', 'Sevara Nazarova', '+998 94 600 40 40', UserRole::Manager);
        $aziz = $user('aziz', 'Aziz Karimov', '+998 90 123 45 67', UserRole::Client);
        $dilnoza = $user('dilnoza', 'Dilnoza Karimova', '+998 93 765 43 21', UserRole::Client);
        $others = [
            ['malika', 'Malika Yusupova', '+998 97 222 10 05', 'Yunusobod, 4 xonali kvartira', ProjectType::Apartment, 112, ProjectStatus::Construction, [100, 100, 100, 100, 90, 85, 0]],
            ['bobur', 'Bobur Toshmatov', '+998 91 400 77 31', 'Chilonzor kotteji', ProjectType::House, 340, ProjectStatus::Construction, [100, 100, 100, 60, 30, 0, 0]],
            ['jasur', 'Jasur Ergashev', '+998 99 310 02 88', 'Sergeli dupleksi', ProjectType::House, 210, ProjectStatus::Paused, [100, 55, 0, 0, 0, 0, 0]],
            ['sardor', 'Sardor Rahimov', '+998 95 101 20 30', 'Mirobod ofisi', ProjectType::Office, 320, ProjectStatus::Design, [100, 5, 0, 0, 0, 0, 0]],
            ['nodira', 'Nodira Aliyeva', '+998 93 111 22 33', 'Zangiota hovli uyi', ProjectType::House, 240, ProjectStatus::Completed, [100, 100, 100, 100, 100, 100, 100]],
        ];

        Project::query()->where('name', 'Qibray hovli uyi')->get()->each->delete();
        $project = Project::create([
            'name' => 'Qibray hovli uyi',
            'type' => ProjectType::House,
            'status' => ProjectStatus::Construction,
            'address' => 'Qibray tumani, Bog‘ishamol MFY',
            'area' => 280,
            'description' => 'Ikki qavatli hovli uy, 4 yotoqxona, garaj. Mijoz istagiga ko‘ra ochiq oshxona-zal.',
            'starts_on' => '2026-03-14',
            'handover_on' => '2027-04-15',
            'manager_id' => $dilshod->id,
        ]);
        $project->clients()->sync([$aziz->id, $dilnoza->id]);

        $stageData = [
            ['Loyihalash va arxitektura', 100, '2026-03-14', '2026-04-30', 'Arxitektura, konstruktiv va muhandislik loyihasi'],
            ['Poydevor', 100, '2026-05-02', '2026-06-20', 'Lentali poydevor, gidroizolyatsiya'],
            ['Devorlar va karkas', 100, '2026-06-22', '2026-10-05', 'G‘isht devorlar, monolit orayopma'],
            ['Tom yopish', 70, '2026-10-08', '2026-12-25', 'Yog‘och karkas, metall cherepitsa, suv quvurlari'],
            ['Muhandislik tarmoqlari', 35, '2026-11-15', '2027-01-31', 'Elektr, suv, kanalizatsiya, isitish'],
            ['Pardozlash ishlari', 0, '2027-02-01', '2027-03-31', 'Suvoq, pol, plitka, bo‘yoq, eshiklar'],
            ['Obodonlashtirish va topshirish', 0, '2027-04-01', '2027-04-15', 'Hovli, darvoza, kalit topshirish'],
        ];
        $stages = [];
        foreach ($stageData as $i => [$name, $progress, $from, $to, $desc]) {
            $stages[] = $project->stages()->create([
                'name' => $name, 'position' => $i, 'progress' => $progress,
                'starts_on' => $from, 'ends_on' => $to, 'description' => $desc,
            ]);
        }

        // Smeta: one lump line per stage, real lines for "Tom yopish" (v1..v3).
        $plans = [95e6, 240e6, 420e6, null, 310e6, 480e6, 120e6];
        $roof = [
            ['Yog‘och to‘sinlar 50×200', 'material', 'm³', 6.5, 4800000],
            ['Metall cherepitsa', 'material', 'm²', 320, 150000],
            ['Gidro- va issiqlik izolyatsiyasi', 'material', 'm²', 300, 95000],
            ['Tom yopish ishlari', 'labor', 'm²', 300, 150000],
            ['Kran va texnika ijarasi', 'equipment', 'kun', 4, 2000000],
            ['Tarnov va suv quvurlari', 'material', 'kompl.', 1, 24300000],
        ];
        $payload = fn (array $roofLines) => collect($stages)->map(fn ($s, $i) => [
            'id' => $s->id,
            'lines' => $plans[$i] === null
                ? array_map(fn ($l) => ['name' => $l[0], 'type' => $l[1], 'unit' => $l[2], 'quantity' => $l[3], 'unit_price' => $l[4]], $roofLines)
                : [['name' => $s->name, 'type' => 'other', 'unit' => 'kompl.', 'quantity' => 1, 'unit_price' => (int) $plans[$i]]],
        ])->all();
        $estimates->save($project, $payload(array_slice($roof, 0, 4)), 'Dastlabki smeta', $dilshod);
        $estimates->save($project, $payload(array_slice($roof, 0, 5)), 'Kran ijarasi qo‘shildi', $dilshod);
        $estimates->save($project, $payload($roof), 'Tarnov va suv quvurlari qo‘shildi', $dilshod);
        $roofLines = $stages[3]->lines()->get()->keyBy('name');

        $payments = [
            ['Avans', '2026-03-12', 400e6, '2026-03-12', 'bank'],
            ['2-to‘lov', '2026-05-15', 300e6, '2026-05-15', 'bank'],
            ['3-to‘lov', '2026-08-20', 250e6, '2026-08-20', 'bank'],
            ['4-to‘lov', '2026-11-10', 170e6, '2026-11-10', 'cash'],
            ['5-to‘lov', now()->addDays(6)->toDateString(), 250e6, null, null],
            ['6-to‘lov', '2027-02-15', 300e6, null, null],
            ['Yakuniy to‘lov', '2027-04-15', 180e6, null, 'Topshirishda'],
        ];
        foreach ($payments as [$title, $due, $amount, $paidOn, $method]) {
            $project->payments()->create([
                'title' => $title, 'due_on' => $due, 'amount' => (int) $amount,
                'status' => $paidOn ? PaymentStatus::Paid : PaymentStatus::Planned,
                'paid_on' => $paidOn, 'paid_amount' => $paidOn ? (int) $amount : null,
                'method' => $paidOn ? PaymentMethod::from($method) : null,
                'note' => $paidOn ? null : $method,
            ]);
        }

        $expenses = [
            ['2026-12-05', 'Metall cherepitsa', 3, 'Metall cherepitsa', CostType::Material, 320, 'm²', 150000, '«Tom-Market» MChJ', true],
            ['2026-12-02', 'Tom yopish ishlari, 2-qism', 3, 'Tom yopish ishlari', CostType::Labor, 9, 'kun', 2500000, 'Usta brigadasi', true],
            ['2026-11-28', 'Elektr kabel VVG 3×2,5', 4, null, CostType::Material, 1200, 'm', 12000, null, true],
            ['2026-11-27', 'Ichki transport', 4, null, CostType::Transport, 1, 'reys', 400000, null, false],
            ['2026-11-25', 'Plastik quvurlar va fitinglar', 4, null, CostType::Material, 1, 'kompl.', 9800000, null, true],
            ['2026-11-20', 'Yog‘och to‘sinlar 50×200', 3, 'Yog‘och to‘sinlar 50×200', CostType::Material, 6.2, 'm³', 5000000, null, true],
            ['2026-11-18', 'Kran ijarasi', 3, 'Kran va texnika ijarasi', CostType::Equipment, 2, 'kun', 3150000, null, true],
            ['2026-10-10', 'Tom yopish ishlari, 1-qism', 3, 'Tom yopish ishlari', CostType::Labor, 1, 'kompl.', 22500000, 'Usta brigadasi', true],
            ['2026-11-10', 'Muhandislik ishlari, avans', 4, null, CostType::Labor, 1, 'kompl.', 68300000, null, true],
            ['2026-10-05', 'Devorlar va karkas', 2, null, CostType::Other, 1, 'kompl.', 412600000, null, true],
            ['2026-06-20', 'Poydevor', 1, null, CostType::Other, 1, 'kompl.', 236800000, null, true],
            ['2026-04-30', 'Loyihalash va arxitektura', 0, null, CostType::Other, 1, 'kompl.', 95000000, null, true],
        ];
        foreach ($expenses as [$date, $title, $stage, $line, $type, $qty, $unit, $price, $supplier, $visible]) {
            $project->expenses()->create([
                'spent_on' => $date, 'title' => $title, 'stage_id' => $stages[$stage]->id,
                'estimate_line_id' => $line ? $roofLines[$line]->id : null,
                'type' => $type, 'quantity' => $qty, 'unit' => $unit, 'unit_price' => $price,
                'amount' => (int) round($qty * $price), 'supplier' => $supplier,
                'visible_to_client' => $visible, 'created_by' => $dilshod->id,
            ]);
        }

        $news = [
            ['2026-11-18', 3, 'Tom karkasi o‘rnatildi, kran 2 kunga ijaraga olindi.', null, null],
            ['2026-11-28', 4, '1-qavat elektr kabellari tortildi. Keyingi hafta — suv quvurlari.', 20, 35],
            ['2026-12-05', 3, 'Metall cherepitsa yotqizish boshlandi, janubiy tomon tayyor.', 55, 70],
        ];
        foreach ($news as [$date, $stage, $body, $from, $to]) {
            $u = $project->updates()->create([
                'stage_id' => $stages[$stage]->id, 'body' => $body,
                'progress_from' => $from, 'progress_to' => $to, 'author_id' => $dilshod->id,
            ]);
            $u->forceFill(['created_at' => $date.' 10:00:00', 'updated_at' => $date.' 10:00:00'])->save();
        }

        $files = [
            [FileCategory::Plan, '1-qavat rejasi', false, ['Dastlabki reja.', 'Zinapoya joyi o‘zgartirildi.', 'Mijoz izohlari bo‘yicha deraza o‘lchamlari.', 'Hammom kengaytirildi (7,2 → 8,6 m²).', 'Oshxona va zal orasidagi devor olib tashlandi, ochiq reja.']],
            [FileCategory::Plan, '2-qavat rejasi', false, ['Dastlabki reja.', 'Yotoqxonalar almashtirildi.', 'Balkon qo‘shildi.', 'Garderob kengaytirildi.']],
            [FileCategory::Plan, 'Bosh reja (uchastka)', false, ['Dastlabki reja.', 'Garaj joyi ko‘chirildi.']],
            [FileCategory::Render, 'Fasad — kunduzi', false, ['Birinchi variant.', 'Rang o‘zgardi.', 'Deraza ramkalari qora.']],
            [FileCategory::Render, 'Mehmonxona interyeri', false, ['Birinchi variant.', 'Yorug‘lik o‘zgartirildi.']],
            [FileCategory::Size, 'Oshxona o‘lchamlari', false, ['Dastlabki o‘lchamlar.', 'Orol stol qo‘shildi.']],
            [FileCategory::Size, 'Hammom va sanuzel', false, ['Dastlabki o‘lchamlar.']],
            [FileCategory::Doc, 'Ichki konstruktiv hisob', true, ['Hisob.', 'Yuklama qayta hisoblandi.']],
            [FileCategory::Doc, 'Pudrat shartnomasi', false, ['Imzolangan shartnoma.']],
            [FileCategory::Doc, 'Smeta (3-versiya)', false, ['1-versiya.', '2-versiya.', '3-versiya.']],
        ];
        foreach ($files as [$category, $title, $hidden, $notes]) {
            $file = $project->files()->create(['category' => $category, 'title' => $title, 'is_hidden' => $hidden, 'created_by' => $dilshod->id]);
            foreach ($notes as $i => $note) {
                $isImage = $category === FileCategory::Render;
                $path = $project->storageDir().'/files/'.$file->id.'/v'.($i + 1).($isImage ? '.svg' : '.txt');
                Storage::put($path, $isImage ? $this->renderSvg($title, $i + 1) : "$title — v".($i + 1)."\n$note\n");
                $file->versions()->create([
                    'number' => $i + 1, 'path' => $path,
                    'original_name' => str($title)->slug().'-v'.($i + 1).($isImage ? '.svg' : '.txt'),
                    'mime' => $isImage ? 'image/svg+xml' : 'text/plain',
                    'size' => Storage::size($path), 'note' => $note, 'uploaded_by' => $dilshod->id,
                ]);
            }
        }

        // The other clients' projects for the manager's list.
        foreach ($others as [$login, $name, $phone, $pName, $type, $area, $status, $progress]) {
            $client = $user($login, $name, $phone, UserRole::Client);
            Project::query()->where('name', $pName)->get()->each->delete();
            $p = Project::create([
                'name' => $pName, 'type' => $type, 'status' => $status, 'area' => $area,
                'address' => 'Toshkent', 'manager_id' => $dilshod->id,
                'starts_on' => '2026-02-01', 'handover_on' => '2027-06-30',
            ]);
            $p->clients()->sync([$client->id]);
            foreach (Project::DEFAULT_STAGES as $i => $stageName) {
                $s = $p->stages()->create(['name' => $stageName, 'position' => $i, 'progress' => $progress[$i]]);
                $p->estimateLines()->create(['stage_id' => $s->id, 'name' => $stageName, 'type' => 'other', 'unit' => 'kompl.', 'quantity' => 1, 'unit_price' => 200e6, 'amount' => 200e6]);
            }
            $paid = (int) round(1400e6 * array_sum($progress) / 700);
            $p->payments()->create(['title' => 'Avans', 'due_on' => '2026-02-01', 'amount' => $paid, 'status' => PaymentStatus::Paid, 'paid_on' => '2026-02-01', 'paid_amount' => $paid, 'method' => PaymentMethod::Bank]);
            if ($status !== ProjectStatus::Completed) {
                $p->payments()->create(['title' => 'Keyingi to‘lov', 'due_on' => now()->addDays(20)->toDateString(), 'amount' => 1400e6 - $paid]);
            }
        }
    }

    private function renderSvg(string $title, int $version): string
    {
        $hue = (crc32($title) + $version * 40) % 360;

        return <<<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="900" viewBox="0 0 1200 900">
  <defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="hsl({$hue},45%,78%)"/><stop offset="1" stop-color="hsl({$hue},30%,92%)"/></linearGradient></defs>
  <rect width="1200" height="900" fill="url(#g)"/>
  <rect x="0" y="700" width="1200" height="200" fill="#a3b18a"/>
  <polygon points="250,420 600,200 950,420" fill="#3f3f46"/>
  <rect x="300" y="420" width="600" height="300" fill="#f4f4f5"/>
  <rect x="360" y="480" width="120" height="110" fill="#27272a"/><rect x="720" y="480" width="120" height="110" fill="#27272a"/>
  <rect x="540" y="560" width="120" height="160" fill="#78350f"/>
  <text x="40" y="80" font-family="Inter, sans-serif" font-size="44" fill="#18181b">{$title} · v{$version}</text>
</svg>
SVG;
    }
}
