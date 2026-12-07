<?php

namespace Tests\Feature;

use Tests\TestCase;
use App\Models\User;
use App\Models\Branch;
use Illuminate\Foundation\Testing\DatabaseTransactions;

class MobileNavbarTest extends TestCase
{
    use DatabaseTransactions;

    protected $user;

    protected function setUp(): void
    {
        parent::setUp();

        $branch = Branch::first() ?? Branch::forceCreate([
            'name' => 'smart Eletronics',
            'code' => 'SE01',
            'status' => 'active'
        ]);

        $this->user = User::first() ?? User::forceCreate([
            'name' => 'luqman',
            'email' => 'admin@admin.com',
            'password' => bcrypt('password'),
            'branch_id' => $branch->id,
        ]);
    }

    public function test_dashboard_renders_mobile_nav_toggler_and_drawer()
    {
        $response = $this->actingAs($this->user)->get('/');
        $response->assertStatus(200);

        // Verify the exact mobile hamburger button from user's screenshot
        $response->assertSee('id="mobileNavToggler"', false);
        $response->assertSee('navbar-toggler align-self-center d-lg-none', false);
        $response->assertSee('feather ft-menu text-white', false);
        $response->assertSee('pointer-events: none', false);

        // Verify the drawer container and CSS classes
        $response->assertSee('class="nav-bottom"', false);
        $response->assertSee('.nav-bottom.header-toggled', false);
        $response->assertSee('.nav-bottom.show', false);

        // Verify that the JS handler unbinds duplicate listeners and manages classes
        $response->assertSee("$('#mobileNavToggler, .navbar-toggler, .page-navigation > .nav-item').off('click')", false);
        $response->assertSee('assets/js/main.js?v=', false);
        $response->assertSee(".addClass('header-toggled show')", false);
        $response->assertSee(".removeClass('header-toggled show')", false);
    }

    public function test_main_js_does_not_contain_conflicting_navbar_toggler_handler()
    {
        $mainJsPath = public_path('assets/js/main.js');
        $this->assertFileExists($mainJsPath);

        $mainJsContent = file_get_contents($mainJsPath);

        // Ensure the old conflicting listener is eliminated from main.js
        $this->assertStringNotContainsString(
            '$(".rt_nav_header.horizontal-layout .nav_wrapper_main .navbar-toggler").on("click"',
            $mainJsContent,
            'main.js must not contain conflicting .navbar-toggler click listener.'
        );
    }
}
