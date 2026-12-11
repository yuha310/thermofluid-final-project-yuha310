
# x方向の微分
function ∂x(field::Field)

    # 1：必要な情報の取得
    grid = field.grid

    Nx = grid.Nx
    Ny = grid.Ny
    dx = grid.dx

    # 2：定義位置に応じた微分
    if field.location == :center

        result = Field(grid, :xface)

        # 内部境界面の差分計算
        for j in 1:Ny
            for i in 2:Nx
                result.data[i,j] =
                    (field.data[i,j] - field.data[i-1,j]) / dx
            end
        end

        # 断熱境界条件
        for j in 1:Ny
            result.data[1,j] = 0.0
            result.data[Nx+1,j] = 0.0
        end

    elseif field.location == :xface

            result = Field(grid, :center)

        # セル中心での差分計算
        for j in 1:Ny
            for i in 1:Nx
                result.data[i,j] =
                    (field.data[i+1,j] - field.data[i,j]) / dx
            end
        end

    else
        error("Invalid field location for ∂x")
    end

    return result
end

# y方向の微分
function ∂y(field::Field)

    # 1：必要な情報の取得
    grid = field.grid

    Nx = grid.Nx
    Ny = grid.Ny
    dy = grid.dy

    # 2：定義位置に応じた微分
    if field.location == :center

        # 出力Fieldの作成
        result = Field(grid, :yface)

        # 内部境界面の差分計算
        for j in 2:Ny
            for i in 1:Nx
                result.data[i,j] = (field.data[i,j] - field.data[i,j-1]) / dy
            end
        end

        # 断熱境界条件
        for i in 1:Nx
            result.data[i,1] = 0.0
            result.data[i,Ny+1] = 0.0
        end

    elseif field.location == :yface

        # 出力Fieldの作成
        result = Field(grid, :center)

        # セル中心での差分計算
        for j in 1:Ny
            for i in 1:Nx
                result.data[i,j] = (field.data[i,j+1] - field.data[i,j]) / dy
            end
        end

    else
        error("Invalid field location for ∂y")
    end

    return result
end

# ラプラシアン
function ∇²(field::Field)

    # 1：入力Fieldの確認
    if field.location != :center
        error("Input field must be :center")
    end

    # 2：ラプラシアンの計算
    result = ∂x(∂x(field)) + ∂y(∂y(field))

    # 3：計算結果を返す
    return result

end


# Field同士の加算
function Base.:+(A::Field, B::Field)

    # 1：Gridの確認
    if A.grid != B.grid
        error("Grid mismatch")
    end

    # 2：定義位置の確認
    if A.location != B.location
        error("Field location mismatch")
    end

    # 3：配列同士の加算
    data = A.data + B.data

    # 4：新しいFieldの生成
    return Field(A.grid, data, A.location)
end

# スカラーとFieldの掛け算
function Base.:*(a::Real, field::Field)

    # 1：配列のスカラー倍
    data = field.data .* a

    # 2：新しいFieldの生成
    return Field(field.grid,data,field.location)

end

# Fieldとスカラーの掛け算
function Base.:*(field::Field, a::Real)

    return a * field

end
