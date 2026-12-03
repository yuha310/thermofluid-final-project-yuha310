## 計算格子を管理する構造体
struct Grid
    Nx::Int
    Ny::Int

    Lx::Float64
    Ly::Float64

    dx::Float64
    dy::Float64
end

# Gridの作成
function Grid(Nx, Ny, Lx, Ly)

    # Nxが正であることを確認
    if Nx <= 0
        error("Nx must be positive")
    end

    # Nyが正であることを確認
    if Ny <= 0
        error("Ny must be positive")
    end

    # Lxが正であることを確認
    if Lx <= 0
        error("Lx must be positive")
    end

    # Lyが正であることを確認
    if Ly <= 0
        error("Ly must be positive")
    end

    dx = Lx / Nx
    dy = Ly / Ny

    return Grid(Nx, Ny, Lx, Ly, dx, dy)
end

# x方向のセル中心座標
function x_centers(grid)
    dx = grid.dx
    Nx = grid.Nx
    return [(i-0.5)*dx for i in 1:Nx]
end

# y方向のセル中心座標
function y_centers(grid)
    dy = grid.dy
    Ny = grid.Ny   
    return [(i-0.5)*dy for i in 1:Ny]
end

# x方向のセル境界面座標
function x_faces(grid)
    dx = grid.dx
    Nx = grid.Nx
    return [(i-1.0)*dx for i in 1:(Nx+1)]
end

# y方向のセル境界面座標
function y_faces(grid)
    dy = grid.dy
    Ny = grid.Ny
    return [(i-1.0)*dy for i in 1:(Ny+1)]
end
