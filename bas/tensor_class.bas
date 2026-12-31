'===============================================================================
' QBNex Standard Library - tensor_class ('$IMPORT:'tensor_class')
'===============================================================================
' The class Tensor: the calls of the module tensor without Tensor_ and without handles,
' written as in PyTorch. Calls are chained.
'
'   DIM a AS Tensor, w AS Tensor
'   a = Tensor.From("[[1, 2], [3, 4]]")
'   a.MatMul(a.Transpose).AddS(1).Print
'   w = Tensor.Randn("2, 1").RequiresGrad.Keep
'   a.MatMul(w).Sum.Backward
'   w.Grad.Print
'
' A variable of the class is a reference: b = a names the same tensor, a.Copy makes
' another. (a.Clone copies the object, not the numbers: use Copy.)
'
' Memory: every call makes a new tensor, those in the middle of a chain too, and it does
' not go with its object. In a loop, take a mark before and release it after:
'
'   mark = Tensor.Mark
'   ...
'   Tensor.Release mark       ' frees all of them but those with w.Keep, and model weights
'
' The variables of tensors that were freed are used no more. a.Free frees one.
' Raw is the handle inside, for the calls that are not here; Tensor.Of(handle) makes an
' object of a handle: Tensor.Of(DF_ToTensor(df, "x, y")) with the module dfai.
' Tensor_Sub is a.Subtract(b): a method cannot have the name of a statement such as SUB.
' Tensor_Strict, Tensor_Seed, Tensor_Device and the like stay as they are.
' Networks are in 'nn_class'. Classes need a QBNex newer than 3.1.0.
' Native: not in the web build.
'===============================================================================

'$IMPORT:'tensor'
'$IMPORT:'oop.class'

CLASS Tensor
    Raw AS LONG

    ' An object for a handle.
    STATIC FUNCTION Of (handle AS LONG) AS Tensor
        Of = MLx_Tensor(handle)
    END FUNCTION

    ' ---- new tensors
    STATIC FUNCTION From (literal AS STRING) AS Tensor
        From = MLx_Tensor(Tensor_From&(literal))
    END FUNCTION

    STATIC FUNCTION Zeros (shape AS STRING) AS Tensor
        Zeros = MLx_Tensor(Tensor_Zeros&(shape))
    END FUNCTION

    STATIC FUNCTION Ones (shape AS STRING) AS Tensor
        Ones = MLx_Tensor(Tensor_Ones&(shape))
    END FUNCTION

    STATIC FUNCTION Full (shape AS STRING, value AS DOUBLE) AS Tensor
        Full = MLx_Tensor(Tensor_Full&(shape, value))
    END FUNCTION

    STATIC FUNCTION Rand (shape AS STRING) AS Tensor
        Rand = MLx_Tensor(Tensor_Rand&(shape))
    END FUNCTION

    STATIC FUNCTION Randn (shape AS STRING) AS Tensor
        Randn = MLx_Tensor(Tensor_Randn&(shape))
    END FUNCTION

    STATIC FUNCTION Randint (low AS _INTEGER64, high AS _INTEGER64, shape AS STRING) AS Tensor
        Randint = MLx_Tensor(Tensor_Randint&(low, high, shape))
    END FUNCTION

    STATIC FUNCTION Randperm (n AS LONG) AS Tensor
        Randperm = MLx_Tensor(Tensor_Randperm&(n))
    END FUNCTION

    STATIC FUNCTION Arange (start AS DOUBLE, finish AS DOUBLE, OPTIONAL stp AS DOUBLE = 1) AS Tensor
        Arange = MLx_Tensor(Tensor_Arange&(start, finish, stp))
    END FUNCTION

    STATIC FUNCTION Linspace (start AS DOUBLE, finish AS DOUBLE, count AS LONG) AS Tensor
        Linspace = MLx_Tensor(Tensor_Linspace&(start, finish, count))
    END FUNCTION

    STATIC FUNCTION Eye (n AS LONG) AS Tensor
        Eye = MLx_Tensor(Tensor_Eye&(n))
    END FUNCTION

    STATIC FUNCTION FromSingles (values() AS SINGLE, OPTIONAL shape AS STRING = "") AS Tensor
        FromSingles = MLx_Tensor(Tensor_FromSingles&(values(), shape))
    END FUNCTION

    STATIC FUNCTION FromDoubles (values() AS DOUBLE, OPTIONAL shape AS STRING = "") AS Tensor
        FromDoubles = MLx_Tensor(Tensor_FromDoubles&(values(), shape))
    END FUNCTION

    STATIC FUNCTION Load (fileName AS STRING, OPTIONAL header AS LONG = 0, OPTIONAL tensorName AS STRING = "") AS Tensor
        Load = MLx_Tensor(Tensor_Load&(fileName, header, tensorName))
    END FUNCTION

    ' ---- memory: Release frees what was made since the mark, except kept tensors
    STATIC FUNCTION Mark () AS _INTEGER64
        Mark = Tensor_Mark&&
    END FUNCTION

    STATIC SUB Release (since AS _INTEGER64)
        Tensor_Release since
    END SUB

    METHOD Keep () AS Tensor
        Tensor_Keep ME.Raw
        Keep = ME
    END METHOD

    METHOD Free ()
        Tensor_Free ME.Raw
        ME.Raw = 0
    END METHOD

    ' A copy with memory of its own.
    METHOD Copy () AS Tensor
        Copy = MLx_Tensor(Tensor_Clone&(ME.Raw))
    END METHOD

    ' ---- looking at it
    METHOD Shape () AS STRING
        Shape = Tensor_Shape$(ME.Raw)
    END METHOD

    METHOD Dim (axis AS LONG) AS _INTEGER64
        Dim = Tensor_Dim&&(ME.Raw, axis)
    END METHOD

    METHOD NDim () AS LONG
        NDim = Tensor_NDim&(ME.Raw)
    END METHOD

    METHOD Size () AS _INTEGER64
        Size = Tensor_Size&&(ME.Raw)
    END METHOD

    METHOD Str () AS STRING
        Str = Tensor_Str$(ME.Raw)
    END METHOD

    METHOD Print ()
        Tensor_Print ME.Raw
    END METHOD

    METHOD Item () AS DOUBLE
        Item = Tensor_Item#(ME.Raw)
    END METHOD

    METHOD Get (index AS STRING) AS DOUBLE
        Get = Tensor_Get#(ME.Raw, index)
    END METHOD

    METHOD At (i AS _INTEGER64) AS DOUBLE
        At = Tensor_At#(ME.Raw, i)
    END METHOD

    METHOD Total () AS DOUBLE
        Total = Tensor_Total#(ME.Raw)
    END METHOD

    METHOD Average () AS DOUBLE
        Average = Tensor_Average#(ME.Raw)
    END METHOD

    METHOD ToSingles (values() AS SINGLE)
        Tensor_ToSingles ME.Raw, values()
    END METHOD

    METHOD ToDoubles (values() AS DOUBLE)
        Tensor_ToDoubles ME.Raw, values()
    END METHOD

    METHOD Save (fileName AS STRING)
        Tensor_Save ME.Raw, fileName
    END METHOD

    METHOD DeviceOf () AS STRING
        DeviceOf = Tensor_DeviceOf$(ME.Raw)
    END METHOD

    ' ---- numbers of this tensor, changed in place
    METHOD Set (index AS STRING, value AS DOUBLE)
        Tensor_Set ME.Raw, index, value
    END METHOD

    METHOD SetAt (i AS _INTEGER64, value AS DOUBLE)
        Tensor_SetAt ME.Raw, i, value
    END METHOD

    ' ---- two tensors
    METHOD Add (other AS Tensor) AS Tensor
        Add = MLx_Tensor(Tensor_Add&(ME.Raw, other.Raw))
    END METHOD

    METHOD Subtract (other AS Tensor) AS Tensor
        Subtract = MLx_Tensor(Tensor_Sub&(ME.Raw, other.Raw))
    END METHOD

    METHOD Mul (other AS Tensor) AS Tensor
        Mul = MLx_Tensor(Tensor_Mul&(ME.Raw, other.Raw))
    END METHOD

    METHOD Div (other AS Tensor) AS Tensor
        Div = MLx_Tensor(Tensor_Div&(ME.Raw, other.Raw))
    END METHOD

    METHOD MatMul (other AS Tensor) AS Tensor
        MatMul = MLx_Tensor(Tensor_MatMul&(ME.Raw, other.Raw))
    END METHOD

    METHOD Pow (other AS Tensor) AS Tensor
        Pow = MLx_Tensor(Tensor_Pow&(ME.Raw, other.Raw))
    END METHOD

    METHOD Maximum (other AS Tensor) AS Tensor
        Maximum = MLx_Tensor(Tensor_Maximum&(ME.Raw, other.Raw))
    END METHOD

    METHOD Minimum (other AS Tensor) AS Tensor
        Minimum = MLx_Tensor(Tensor_Minimum&(ME.Raw, other.Raw))
    END METHOD

    METHOD Compare (op AS STRING, other AS Tensor) AS Tensor
        Compare = MLx_Tensor(Tensor_Compare&(ME.Raw, op, other.Raw))
    END METHOD

    ' ---- a tensor and a number
    METHOD AddS (value AS DOUBLE) AS Tensor
        AddS = MLx_Tensor(Tensor_AddS&(ME.Raw, value))
    END METHOD

    METHOD SubS (value AS DOUBLE) AS Tensor
        SubS = MLx_Tensor(Tensor_SubS&(ME.Raw, value))
    END METHOD

    METHOD RSubS (value AS DOUBLE) AS Tensor
        RSubS = MLx_Tensor(Tensor_RSubS&(value, ME.Raw))
    END METHOD

    METHOD MulS (value AS DOUBLE) AS Tensor
        MulS = MLx_Tensor(Tensor_MulS&(ME.Raw, value))
    END METHOD

    METHOD DivS (value AS DOUBLE) AS Tensor
        DivS = MLx_Tensor(Tensor_DivS&(ME.Raw, value))
    END METHOD

    METHOD RDivS (value AS DOUBLE) AS Tensor
        RDivS = MLx_Tensor(Tensor_RDivS&(value, ME.Raw))
    END METHOD

    METHOD PowS (value AS DOUBLE) AS Tensor
        PowS = MLx_Tensor(Tensor_PowS&(ME.Raw, value))
    END METHOD

    METHOD CompareS (op AS STRING, value AS DOUBLE) AS Tensor
        CompareS = MLx_Tensor(Tensor_CompareS&(ME.Raw, op, value))
    END METHOD

    ' ---- each number
    METHOD Neg () AS Tensor
        Neg = MLx_Tensor(Tensor_Neg&(ME.Raw))
    END METHOD

    METHOD Exp () AS Tensor
        Exp = MLx_Tensor(Tensor_Exp&(ME.Raw))
    END METHOD

    METHOD Log () AS Tensor
        Log = MLx_Tensor(Tensor_Log&(ME.Raw))
    END METHOD

    METHOD Sqrt () AS Tensor
        Sqrt = MLx_Tensor(Tensor_Sqrt&(ME.Raw))
    END METHOD

    METHOD Abs () AS Tensor
        Abs = MLx_Tensor(Tensor_Abs&(ME.Raw))
    END METHOD

    METHOD Sin () AS Tensor
        Sin = MLx_Tensor(Tensor_Sin&(ME.Raw))
    END METHOD

    METHOD Cos () AS Tensor
        Cos = MLx_Tensor(Tensor_Cos&(ME.Raw))
    END METHOD

    METHOD Tanh () AS Tensor
        Tanh = MLx_Tensor(Tensor_Tanh&(ME.Raw))
    END METHOD

    METHOD Sigmoid () AS Tensor
        Sigmoid = MLx_Tensor(Tensor_Sigmoid&(ME.Raw))
    END METHOD

    METHOD Relu () AS Tensor
        Relu = MLx_Tensor(Tensor_Relu&(ME.Raw))
    END METHOD

    METHOD LeakyRelu (OPTIONAL slope AS DOUBLE = 0.01) AS Tensor
        LeakyRelu = MLx_Tensor(Tensor_LeakyRelu&(ME.Raw, slope))
    END METHOD

    METHOD Gelu () AS Tensor
        Gelu = MLx_Tensor(Tensor_Gelu&(ME.Raw))
    END METHOD

    METHOD Silu () AS Tensor
        Silu = MLx_Tensor(Tensor_Silu&(ME.Raw))
    END METHOD

    METHOD Softplus () AS Tensor
        Softplus = MLx_Tensor(Tensor_Softplus&(ME.Raw))
    END METHOD

    METHOD Clip (low AS DOUBLE, high AS DOUBLE) AS Tensor
        Clip = MLx_Tensor(Tensor_Clip&(ME.Raw, low, high))
    END METHOD

    METHOD Apply (func AS STRING, OPTIONAL a AS DOUBLE = 0, OPTIONAL b AS DOUBLE = 0) AS Tensor
        Apply = MLx_Tensor(Tensor_Apply&(ME.Raw, func, a, b))
    END METHOD

    METHOD Softmax (OPTIONAL axis AS LONG = -1) AS Tensor
        Softmax = MLx_Tensor(Tensor_Softmax&(ME.Raw, axis))
    END METHOD

    METHOD LogSoftmax (OPTIONAL axis AS LONG = -1) AS Tensor
        LogSoftmax = MLx_Tensor(Tensor_LogSoftmax&(ME.Raw, axis))
    END METHOD

    METHOD OneHot (classes AS LONG) AS Tensor
        OneHot = MLx_Tensor(Tensor_OneHot&(ME.Raw, classes))
    END METHOD

    METHOD Where (a AS Tensor, b AS Tensor) AS Tensor
        Where = MLx_Tensor(Tensor_Where&(ME.Raw, a.Raw, b.Raw))
    END METHOD

    ' ---- along an axis, or all of it
    METHOD Sum (OPTIONAL axis AS LONG = TENSOR_ALL, OPTIONAL keepdim AS LONG = 0) AS Tensor
        Sum = MLx_Tensor(Tensor_Sum&(ME.Raw, axis, keepdim))
    END METHOD

    METHOD Mean (OPTIONAL axis AS LONG = TENSOR_ALL, OPTIONAL keepdim AS LONG = 0) AS Tensor
        Mean = MLx_Tensor(Tensor_Mean&(ME.Raw, axis, keepdim))
    END METHOD

    METHOD Max (OPTIONAL axis AS LONG = TENSOR_ALL, OPTIONAL keepdim AS LONG = 0) AS Tensor
        Max = MLx_Tensor(Tensor_Max&(ME.Raw, axis, keepdim))
    END METHOD

    METHOD Min (OPTIONAL axis AS LONG = TENSOR_ALL, OPTIONAL keepdim AS LONG = 0) AS Tensor
        Min = MLx_Tensor(Tensor_Min&(ME.Raw, axis, keepdim))
    END METHOD

    METHOD Var (OPTIONAL axis AS LONG = TENSOR_ALL, OPTIONAL keepdim AS LONG = 0) AS Tensor
        Var = MLx_Tensor(Tensor_Var&(ME.Raw, axis, keepdim))
    END METHOD

    METHOD Std (OPTIONAL axis AS LONG = TENSOR_ALL, OPTIONAL keepdim AS LONG = 0) AS Tensor
        Std = MLx_Tensor(Tensor_Std&(ME.Raw, axis, keepdim))
    END METHOD

    METHOD Prod (OPTIONAL axis AS LONG = TENSOR_ALL, OPTIONAL keepdim AS LONG = 0) AS Tensor
        Prod = MLx_Tensor(Tensor_Prod&(ME.Raw, axis, keepdim))
    END METHOD

    METHOD ArgMax (OPTIONAL axis AS LONG = TENSOR_ALL, OPTIONAL keepdim AS LONG = 0) AS Tensor
        ArgMax = MLx_Tensor(Tensor_ArgMax&(ME.Raw, axis, keepdim))
    END METHOD

    METHOD ArgMin (OPTIONAL axis AS LONG = TENSOR_ALL, OPTIONAL keepdim AS LONG = 0) AS Tensor
        ArgMin = MLx_Tensor(Tensor_ArgMin&(ME.Raw, axis, keepdim))
    END METHOD

    METHOD CumSum (OPTIONAL axis AS LONG = TENSOR_ALL) AS Tensor
        CumSum = MLx_Tensor(Tensor_CumSum&(ME.Raw, axis))
    END METHOD

    ' ---- shapes and parts
    METHOD Reshape (shape AS STRING) AS Tensor
        Reshape = MLx_Tensor(Tensor_Reshape&(ME.Raw, shape))
    END METHOD

    METHOD Permute (order AS STRING) AS Tensor
        Permute = MLx_Tensor(Tensor_Permute&(ME.Raw, order))
    END METHOD

    METHOD Transpose (OPTIONAL a AS LONG = -2, OPTIONAL b AS LONG = -1) AS Tensor
        Transpose = MLx_Tensor(Tensor_Transpose&(ME.Raw, a, b))
    END METHOD

    METHOD Flatten () AS Tensor
        Flatten = MLx_Tensor(Tensor_Flatten&(ME.Raw))
    END METHOD

    METHOD Squeeze (OPTIONAL axis AS LONG = TENSOR_ALL) AS Tensor
        Squeeze = MLx_Tensor(Tensor_Squeeze&(ME.Raw, axis))
    END METHOD

    METHOD Unsqueeze (axis AS LONG) AS Tensor
        Unsqueeze = MLx_Tensor(Tensor_Unsqueeze&(ME.Raw, axis))
    END METHOD

    METHOD Slice (axis AS LONG, first AS _INTEGER64, last AS _INTEGER64, OPTIONAL stp AS _INTEGER64 = 1) AS Tensor
        Slice = MLx_Tensor(Tensor_Slice&(ME.Raw, axis, first, last, stp))
    END METHOD

    METHOD Row (i AS _INTEGER64) AS Tensor
        Row = MLx_Tensor(Tensor_Row&(ME.Raw, i))
    END METHOD

    METHOD Column (j AS _INTEGER64) AS Tensor
        Column = MLx_Tensor(Tensor_Column&(ME.Raw, j))
    END METHOD

    METHOD Take (axis AS LONG, i AS _INTEGER64) AS Tensor
        Take = MLx_Tensor(Tensor_Take&(ME.Raw, axis, i))
    END METHOD

    METHOD Select (axis AS LONG, idx AS Tensor) AS Tensor
        Select = MLx_Tensor(Tensor_Select&(ME.Raw, axis, idx.Raw))
    END METHOD

    METHOD Concat (other AS Tensor, OPTIONAL axis AS LONG = 0) AS Tensor
        Concat = MLx_Tensor(Tensor_Concat&(Tensor_List$(ME.Raw, other.Raw), axis))
    END METHOD

    METHOD Stack (other AS Tensor, OPTIONAL axis AS LONG = 0) AS Tensor
        Stack = MLx_Tensor(Tensor_Stack&(Tensor_List$(ME.Raw, other.Raw), axis))
    END METHOD

    ' ---- gradients and devices
    METHOD RequiresGrad (OPTIONAL flag AS LONG = -1) AS Tensor
        Tensor_RequiresGrad ME.Raw, flag
        RequiresGrad = ME
    END METHOD

    METHOD Backward ()
        Tensor_Backward ME.Raw
    END METHOD

    METHOD ZeroGrad ()
        Tensor_ZeroGrad ME.Raw
    END METHOD

    METHOD Grad () AS Tensor
        Grad = MLx_Tensor(Tensor_Grad&(ME.Raw))
    END METHOD

    METHOD Detach () AS Tensor
        Detach = MLx_Tensor(Tensor_Detach&(ME.Raw))
    END METHOD

    METHOD To (dev AS STRING) AS Tensor
        To = MLx_Tensor(Tensor_To&(ME.Raw, dev))
    END METHOD

    METHOD Loss (target AS Tensor, kind AS STRING) AS Tensor
        Loss = MLx_Tensor(Tensor_Loss&(ME.Raw, target.Raw, kind))
    END METHOD
END CLASS

FUNCTION MLx_Tensor (handle AS LONG) AS Tensor
    DIM made AS Tensor
    made.Raw = handle
    MLx_Tensor = made
END FUNCTION
