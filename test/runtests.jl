using Test

include("../src/grid.jl")
include("../src/field.jl")
include("../src/operations.jl")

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

## 一階微分のテスト
@testset "First derivative tests" begin

    grid = Grid(4, 8, 1.0, 1.0)

    T = Field(grid, :center)
    set!(T, (x, y) -> x^2 + y^2)

    dTdx = ∂x(T)
    dTdy = ∂y(T)

    # 定義位置の確認
    @test dTdx.location == :xface
    @test dTdy.location == :yface

    # 配列サイズの確認
    @test size(dTdx.data) == (5,8)
    @test size(dTdy.data) == (4,9)

    # Gridの確認
    @test dTdx.grid == grid
    @test dTdy.grid == grid

    # 内部境界面の微分値の確認
    @test dTdx.data[2,1] ≈ 0.5
    @test dTdx.data[4,8] ≈ 1.5

    @test dTdy.data[1,2] ≈ 0.25
    @test dTdy.data[4,8] ≈ 1.75

    # 断熱境界条件の確認
    @test all(dTdx.data[1,:] .== 0.0)
    @test all(dTdx.data[5,:] .== 0.0)

    @test all(dTdy.data[:,1] .== 0.0)
    @test all(dTdy.data[:,9] .== 0.0)

    # 不正な定義位置の確認
    @test_throws ErrorException ∂x(Field(grid, :yface))
    @test_throws ErrorException ∂y(Field(grid, :xface))
end

## 二階微分のテスト
@testset "Second derivative tests" begin

    grid = Grid(4, 8, 1.0, 1.0)

    T = Field(grid, :center)
    set!(T, (x, y) -> x^2 + y^2)

    # 1：二階微分の計算
    d2Tdx2 = ∂x(∂x(T))
    d2Tdy2 = ∂y(∂y(T))

    # 2：定義位置の確認
    @test d2Tdx2.location == :center
    @test d2Tdy2.location == :center

    # 3：配列サイズの確認
    @test size(d2Tdx2.data) == (4,8)
    @test size(d2Tdy2.data) == (4,8)

    # 4：Gridの確認
    @test d2Tdx2.grid == grid
    @test d2Tdy2.grid == grid

    # 5：内部セルの微分値の確認
    @test all(d2Tdx2.data[2:end-1,:] .≈ 2.0)
    @test all(d2Tdy2.data[:,2:end-1] .≈ 2.0)

    # 6：領域端に隣接するセルの微分値の確認
    @test all(d2Tdx2.data[1,:] .≈ 2.0)
    @test all(d2Tdx2.data[end,:] .≈ -6.0)

    @test all(d2Tdy2.data[:,1] .≈ 2.0)
    @test all(d2Tdy2.data[:,end] .≈ -14.0)
end

## ラプラシアンのテスト
@testset "Laplacian tests" begin

    grid = Grid(4, 8, 1.0, 1.0)

    T = Field(grid, :center)
    set!(T, (x, y) -> x^2 + y^2)

    L = ∇²(T)

    # 1：定義位置の確認
    @test L.location == :center

    # 2：配列サイズの確認
    @test size(L.data) == (4,8)

    # 3：Gridの確認
    @test L.grid == grid

    # 4：内部セルの計算結果の確認
    @test all(L.data[2:end-1, 2:end-1] .≈ 4.0)

    # 5：領域端に隣接するセルの確認
    @test all(L.data[1,1:end-1] .≈ 4.0)
    @test all(L.data[1:end-1,1] .≈ 4.0)

    @test all(L.data[1:end-1,end] .≈ -12.0)
    @test all(L.data[end,1:end-1] .≈ -4.0)

    @test L.data[end,end] ≈ -20.0

    # 6：一様な温度分布に対する確認
    set!(T,20.0)
    L = ∇²(T)

    @test all(L.data .≈ 0.0)

    # 7：不正な入力の確認
    @test_throws ErrorException ∇²(Field(grid, :xface))
    @test_throws ErrorException ∇²(Field(grid, :yface))
end

## Field同士の加算のテスト
@testset "Field addition tests" begin

    grid = Grid(4, 8, 1.0, 1.0)

    A = Field(grid, :center)
    B = Field(grid, :center)

    set!(A, 10.0)
    set!(B, 20.0)

    C = A + B

    # 1：加算結果の確認
    @test all(C.data .≈ 30.0)

    # 2：定義位置の確認
    @test C.location == :center

    # 3：配列サイズの確認
    @test size(C.data) == (4,8)

    # 4：Gridの確認
    @test C.grid == grid

    # 5：元のFieldが変更されていないことの確認
    @test all(A.data .≈ 10.0)
    @test all(B.data .≈ 20.0)

    # 6：異なる定義位置のFieldの加算
    u = Field(grid, :xface)
    @test_throws ErrorException A + u

    # 7：異なるGridのFieldの加算
    grid2 = Grid(4, 8, 2.0, 1.0)
    D = Field(grid2, :center)
    @test_throws ErrorException A + D
end

## Fieldのスカラー倍のテスト
@testset "Field scalar multiplication tests" begin

    grid = Grid(4, 8, 1.0, 1.0)

    A = Field(grid, :center)
    set!(A, 10.0)

    B = 2.0 * A
    C = A * 3.0
    D = -2 * A
    E = 0 * A

    # 1：計算結果の確認
    @test all(B.data .≈ 20.0)
    @test all(C.data .≈ 30.0)
    @test all(D.data .≈ -20.0)
    @test all(E.data .≈ 0.0)

    # 2：定義位置の確認
    @test B.location == :center
    @test C.location == :center
    @test D.location == :center
    @test E.location == :center

    # 3：配列サイズの確認
    @test size(B.data) == (4,8)
    @test size(C.data) == (4,8)
    @test size(D.data) == (4,8)
    @test size(E.data) == (4,8)

    # 4：Gridの確認
    @test B.grid == grid
    @test C.grid == grid
    @test D.grid == grid
    @test E.grid == grid

    # 5：元のFieldが変更されていないことの確認
    @test all(A.data .== 10.0)

    # 6：異なるGrid・定義位置での確認
    grid2 = Grid(10, 20, 2.0, 1.0)

    u = Field(grid2, :xface)
    set!(u, 5.0)

    F = 2.0 * u

    # 計算結果の確認
    @test all(F.data .≈ 10.0)

    # 定義位置の確認
    @test F.location == :xface

    # 配列サイズの確認
    @test size(F.data) == (11,20)

    # Gridの確認
    @test F.grid == grid2
end