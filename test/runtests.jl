using Test

include("../src/grid.jl")
include("../src/field.jl")

##Gridのテスト
@testset "Grid tests" begin

    grid = Grid(4, 8, 1.0, 1.0)

    # 格子数の確認
    @test grid.Nx == 4
    @test grid.Ny == 8

    # 領域長さの確認
    @test grid.Lx == 1.0
    @test grid.Ly == 1.0

    # 格子幅の確認
    @test grid.dx ≈ 0.25
    @test grid.dy ≈ 0.125

    # セル中心座標の確認
    @test x_centers(grid) ≈ [0.125, 0.375, 0.625, 0.875]
    @test y_centers(grid) ≈ [0.0625, 0.1875, 0.3125, 0.4375, 0.5625, 0.6875, 0.8125, 0.9375]

    # セル境界面座標の確認
    @test x_faces(grid) ≈ [0.0, 0.25, 0.5, 0.75, 1.0]
    @test y_faces(grid) ≈ [0.0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 1.0]

    # 不正な入力の確認
    @test_throws ErrorException Grid(0, 8, 1.0, 1.0)
    @test_throws ErrorException Grid(4, -2, 1.0, 1.0)
    @test_throws ErrorException Grid(4, 8, 0.0, 1.0)
    @test_throws ErrorException Grid(4, 8, 1.0, -1.0)

end

##Field用テスト
@testset "Field tests" begin

    grid = Grid(4, 8, 1.0, 1.0)

    T = Field(grid, :center)
    u = Field(grid, :xface)
    v = Field(grid, :yface)

    # 配列サイズの確認
    @test size(T.data) == (4,8)
    @test size(u.data) == (5,8)
    @test size(v.data) == (4,9)

    # 初期値の確認
    @test all(T.data .==0.0)
    @test all(u.data .==0.0)
    @test all(v.data .==0.0)

    # 定義位置の確認
    @test T.location == :center
    @test u.location == :xface
    @test v.location == :yface

    # Gridの確認
    @test T.grid == grid
    @test u.grid == grid
    @test v.grid == grid

     # 一様な初期値の設定
    set!(T, 20.0)
    set!(u, 2.0)
    set!(v, 3)

    # 全要素の値の確認
    @test all(T.data .==20.0)
    @test all(u.data .==2.0)
    @test all(v.data .==3)

    # 座標に依存する初期値の設定
    set!(T, (x, y) -> x + y)
    set!(u, (x, y) -> x + y)
    set!(v, (x, y) -> x + y)

    # 各Fieldの最初と最後の要素の確認
    @test T.data[1,1] ≈ 0.1875
    @test T.data[4,8] ≈ 1.8125

    @test u.data[1,1] ≈ 0.0625
    @test u.data[5,8] ≈ 1.9375

    @test v.data[1,1] ≈ 0.125
    @test v.data[4,9] ≈ 1.875

    # 不正な配列サイズの確認
    @test_throws ErrorException Field(grid, zeros(3, 8), :center)
    @test_throws ErrorException Field(grid, zeros(4, 8), :xface)
    @test_throws ErrorException Field(grid, zeros(4, 8), :yface)

    # 不正な定義位置の確認
    @test_throws ErrorException Field(grid, zeros(4, 8), :abc)

end