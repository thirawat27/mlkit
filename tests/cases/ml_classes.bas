' tensor_class and nn_class: the classes Tensor, Model and Optimizer, chained calls.
' Results that depend on floating point rounding are printed as pass/fail.
$CONSOLE:ONLY
'$IMPORT:'nn_class'
'$IMPORT:'dfai'
DIM a AS Tensor, b AS Tensor, w AS Tensor, x AS Tensor, y AS Tensor, loss AS Tensor
DIM net AS NEW Model, again AS NEW Model, opt AS Optimizer
DIM i AS LONG, l AS DOUBLE, live AS LONG, mark AS _INTEGER64, df AS LONG
REDIM v(0 TO 2) AS DOUBLE
Tensor_Device "cpu"
Tensor_Seed 3

' ---- tensors: chains leave a tensor alone; a reference names the same one
a = Tensor.From("[[1, 2], [3, 4]]")
a.MatMul(a.Transpose).AddS(1).Print
PRINT a.Shape; a.Dim(0); a.NDim; a.Size; a.Get("1, 0"); a.At(3); a.Total; a.Average
PRINT a.Sum.Item; a.Sum(0).Str; " "; a.Mean(1, -1).Str; " "; a.ArgMax(1).Str
PRINT a.Mul(a).Subtract(a).Str; " "; a.RSubS(10).Str; " "; a.RDivS(12).Str
PRINT a.Compare(">", Tensor.Full("2, 2", 2.5)).Where(a, Tensor.Zeros("2, 2")).Str; " "; a.CompareS("<", 3).Str
PRINT a.Reshape("4").Slice(0, 1, 3).Str; " "; a.Row(1).Str; " "; a.Column(1).Str; " "; a.Select(0, Tensor.From("[1, 1]")).Str
PRINT a.Concat(a, 1).Shape; a.Stack(a).Shape; a.Unsqueeze(0).Shape; a.Flatten.Shape; Tensor.Arange(0, 6, 2).Str
b = a
b.Set "0, 0", 9
PRINT a.At(0);
b = a.Copy
b.SetAt 0, 5
PRINT a.At(0); b.At(0)
v(0) = 1.5: v(1) = 2.5: v(2) = 3.5
b = Tensor.FromDoubles(v())
b.MulS(2).ToDoubles v()
PRINT v(0); v(1); v(2)
b.Save "ml_classes.npy"
PRINT "file "; Tensor.Load("ml_classes.npy").Str
KILL "ml_classes.npy"

' ---- gradients: d/dw sum((x w)^2)
x = Tensor.From("[[1, 2]]")
w = Tensor.From("[[3], [4]]").RequiresGrad.Keep
x.MatMul(w).PowS(2).Sum.Backward
PRINT "grad "; w.Grad.Str
w.ZeroGrad
w.Free

' ---- a network learns XOR
x = Tensor.From("[[0, 0], [0, 1], [1, 0], [1, 1]]")
y = Tensor.From("[0, 1, 1, 0]")
net.Linear(2, 16).Tanh.Linear(16, 2)
PRINT net.Summary
PRINT net.ParamCount; net.Weight("0.weight").Shape
opt = net.Optimizer("adam", 0.05)
l = net.Fit(opt, x, y, "cross_entropy", 300, 4, 0)
PRINT "loss small:"; l < 0.05
net.Classify(x).Print
PRINT "accuracy"; net.Evaluate(x, y); NN_Accuracy#(net.Predict(x).Raw, y.Raw)
net.Save "ml_classes.safetensors"
again.Layer("linear 2 16").Tanh.Layer("linear 16 2").Load "ml_classes.safetensors"
PRINT "same after load:"; net.Predict(x).Subtract(again.Predict(x)).Abs.Max.Item = 0
KILL "ml_classes.safetensors"

' ---- a step at a time, with a mark: nothing is left behind
opt.SetLR 0.01
PRINT "rate"; opt.LR
live = Tensor_Count
FOR i = 1 TO 50
    mark = Tensor.Mark
    opt.ZeroGrad
    loss = net.Train(-1).Forward(x).Loss(y, "cross_entropy")
    loss.Backward
    l = opt.ClipGrad(1)
    opt.Step
    l = loss.Item
    Tensor.Release mark
NEXT
PRINT "steps:"; l < 0.05; "left"; Tensor_Count - live
mark = Tensor.Mark
b = Average2(a, a.MulS(3)).Keep
Tensor.Release mark
PRINT "kept "; b.Str; Tensor_Count - live
b.Free
PRINT Tensor_Count - live

' ---- with a frame
df = DF_ParseCSV("p,q" + CHR$(10) + "1,2" + CHR$(10) + "3,4")
PRINT Tensor.Of(DF_ToTensor(df, "p, q")).AddS(1).Str
DF_Free df
opt.Free: net.Free: again.Free

' ---- errors: as with the handles
Tensor_Strict 0
b = a.MatMul(Tensor.Ones("3, 3"))
PRINT b.Raw; LEN(LastError$) > 0

FUNCTION Average2 (p AS Tensor, q AS Tensor) AS Tensor
    Average2 = p.Add(q).DivS(2)
END FUNCTION
