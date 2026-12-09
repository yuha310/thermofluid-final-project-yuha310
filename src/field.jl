struct Field
    grid::Grid
    data::Matrix{Float64}
    location::Symbol

    # 内部コンストラクタ
    function Field(grid, data, location)

        # ① 格子数の取得
        Nx = grid.Nx
        Ny = grid.Ny

        # ② 定義位置に応じた配列サイズの取得
        if location == :center
            expected_size = (Nx, Ny)

        elseif location == :xface
            expected_size = (Nx+1, Ny)

        elseif location == :yface
            expected_size = (Nx, Ny+1)

        else
            error("Invalid field location")
        end

        # ③ 配列サイズの確認
        if size(data) != expected_size
            error("Invalid data size")
        end

        # ④ Fieldの生成
        return new(grid, data, location)
    end
end

# Fieldの作成
function Field(grid, location)

    # 格子数の取得
    Nx = grid.Nx
    Ny = grid.Ny

    # 定義位置に応じた配列の作成
    if location == :center
        data = zeros(Nx,Ny)

    elseif location == :xface
        data = zeros(Nx+1,Ny)

    elseif location == :yface
        data = zeros(Nx,Ny+1)

    else
        error("location must be either :center,:xface,or :yface")

    end

    return Field(grid, data, location)
end

# 一様な初期値の設定
function set!(field::Field, value::Real)

    # Field内部の配列の全要素を更新する
    fill!(field.data,value)

    return field
end

# 座標に依存する初期値の設定
function set!(field::Field, f::Function)

    # Gridの取得
    grid = field.grid

    # ① 定義位置に応じた座標の取得
    if field.location == :center
        x = x_centers(grid)
        y = y_centers(grid)

    elseif field.location == :xface
        x = x_faces(grid)
        y = y_centers(grid)

    elseif field.location == :yface
        x = x_centers(grid)
        y = y_faces(grid)

    else
        error("Invalid field location")
    end

    # ② 全要素の値を更新
    for j in 1:length(y)
        for i in 1:length(x)

            field.data[i,j] = f(x[i], y[j])

        end
    end

    return field
end