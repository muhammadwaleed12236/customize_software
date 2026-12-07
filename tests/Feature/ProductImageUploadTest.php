<?php

namespace Tests\Feature;

use Tests\TestCase;
use App\Models\User;
use App\Models\Branch;
use App\Models\Category;
use App\Models\Subcategory;
use App\Models\Brand;
use App\Models\Unit;
use App\Models\Product;
use Illuminate\Http\UploadedFile;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\File;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;

class ProductImageUploadTest extends TestCase
{
    use DatabaseTransactions;

    protected User $user;
    protected Branch $branch;
    protected Category $category;
    protected Subcategory $subcategory;
    protected Brand $brand;
    protected Unit $unit;
    protected array $createdFiles = [];

    protected function setUp(): void
    {
        parent::setUp();

        $this->branch = Branch::first() ?? Branch::forceCreate([
            'name' => 'Test Branch',
            'code' => 'TB01',
            'status' => 'active',
        ]);

        $this->user = User::first() ?? User::forceCreate([
            'name' => 'Admin',
            'email' => 'admin@admin.com',
            'password' => bcrypt('password'),
            'branch_id' => $this->branch->id,
        ]);

        // Ensure permissions exist and are assigned
        foreach (['product.view', 'product.create', 'product.edit'] as $perm) {
            Permission::findOrCreate($perm, 'web');
        }
        $role = Role::findOrCreate('super admin', 'web');
        $role->givePermissionTo(['product.view', 'product.create', 'product.edit']);
        if (!$this->user->hasRole('super admin')) {
            $this->user->assignRole($role);
        }

        $this->category = Category::first() ?? Category::forceCreate(['name' => 'Fan']);
        $this->subcategory = Subcategory::first() ?? Subcategory::forceCreate([
            'category_id' => $this->category->id,
            'name' => 'Ceiling Fan',
        ]);
        $this->brand = Brand::first() ?? Brand::forceCreate(['name' => 'Pak Fans']);
        $this->unit = Unit::first() ?? Unit::forceCreate(['name' => 'PIECES']);
    }

    protected function tearDown(): void
    {
        foreach ($this->createdFiles as $filename) {
            foreach ([public_path('uploads/products/' . $filename), base_path('uploads/products/' . $filename)] as $path) {
                if (File::exists($path)) {
                    @File::delete($path);
                }
            }
        }
        parent::tearDown();
    }

    public function test_product_update_saves_uploaded_image_to_database_and_renders_in_edit_and_index()
    {
        $product = Product::forceCreate([
            'creater_id' => $this->user->id,
            'branch_id' => $this->branch->id,
            'category_id' => $this->category->id,
            'sub_category_id' => $this->subcategory->id,
            'brand_id' => $this->brand->id,
            'unit_id' => $this->unit->id,
            'item_code' => 'TEST-IMG-' . rand(1000, 9999),
            'item_name' => 'Test Fan Image',
            'model' => 'Phantom',
            'image' => 'nonexistent_legacy_file.jpg',
            'price' => 8500,
            'wholesale_price' => 8000,
        ]);

        // Missing legacy file should gracefully fall back in edit and index views
        $editBefore = $this->actingAs($this->user)->get(route('products.edit', $product->id));
        $editBefore->assertStatus(200);
        $editBefore->assertDontSee('nonexistent_legacy_file.jpg', false);
        $editBefore->assertDontSee('placeholder-img.png', false);

        // Upload a real fake image via product.update
        $fakeImage = UploadedFile::fake()->image('fan_photo.jpg', 200, 200);

        $response = $this->actingAs($this->user)->put(route('product.update', $product->id), [
            'branch_id' => $this->branch->id,
            'category_id' => $this->category->id,
            'sub_category_id' => $this->subcategory->id,
            'brand_id' => $this->brand->id,
            'unit' => $this->unit->id,
            'item_code' => $product->item_code,
            'product_name' => $product->item_name,
            'model' => 'Phantom',
            'price' => 8500,
            'wholesale_price' => 8000,
            'packing_type' => 'Standard',
            'image' => $fakeImage,
        ]);

        $response->assertRedirect(route('product'));
        $response->assertSessionHas('success');

        $product->refresh();
        $this->assertNotNull($product->image);
        $this->assertNotEquals('nonexistent_legacy_file.jpg', $product->image);
        $this->createdFiles[] = $product->image;

        $this->assertFileExists(public_path('uploads/products/' . $product->image));
        $this->assertFileExists(base_path('uploads/products/' . $product->image));

        // Verify fallback image route works for shared hosting
        $imgResp = $this->get('/uploads/products/' . $product->image);
        $imgResp->assertStatus(200);

        // Verify edit page now renders the saved image URL
        $editAfter = $this->actingAs($this->user)->get(route('products.edit', $product->id));
        $editAfter->assertStatus(200);
        $editAfter->assertSee('uploads/products/' . $product->image, false);

        // Verify index page renders the saved image URL and zoom modal
        $indexAfter = $this->actingAs($this->user)->get(route('product'));
        $indexAfter->assertStatus(200);
        $indexAfter->assertSee('uploads/products/' . $product->image, false);
        $indexAfter->assertSee('id="productImageZoomModal"', false);
        $indexAfter->assertSee('data-full-img=', false);
        $indexAfter->assertSee("$('#productImageZoomModal').modal('show')", false);
    }

    public function test_product_update_can_remove_existing_image()
    {
        $fakeImage = UploadedFile::fake()->image('old_photo.png', 100, 100);
        $filename = 'test_remove_' . time() . '.png';
        File::ensureDirectoryExists(public_path('uploads/products'), 0755, true);
        $fakeImage->move(public_path('uploads/products'), $filename);
        $this->createdFiles[] = $filename;

        $product = Product::forceCreate([
            'creater_id' => $this->user->id,
            'branch_id' => $this->branch->id,
            'category_id' => $this->category->id,
            'sub_category_id' => $this->subcategory->id,
            'brand_id' => $this->brand->id,
            'unit_id' => $this->unit->id,
            'item_code' => 'TEST-RM-' . rand(1000, 9999),
            'item_name' => 'Test Remove Image',
            'model' => 'Savior',
            'image' => $filename,
            'price' => 9000,
            'wholesale_price' => 8500,
        ]);

        $response = $this->actingAs($this->user)->put(route('product.update', $product->id), [
            'branch_id' => $this->branch->id,
            'category_id' => $this->category->id,
            'sub_category_id' => $this->subcategory->id,
            'brand_id' => $this->brand->id,
            'unit' => $this->unit->id,
            'item_code' => $product->item_code,
            'product_name' => $product->item_name,
            'model' => 'Savior',
            'price' => 9000,
            'wholesale_price' => 8500,
            'packing_type' => 'Standard',
            'remove_image' => '1',
        ]);

        $response->assertRedirect(route('product'));
        $product->refresh();
        $this->assertNull($product->image);
        $this->assertFileDoesNotExist(public_path('uploads/products/' . $filename));
    }
}
