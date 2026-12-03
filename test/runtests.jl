using Test

include("../src/grid.jl")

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