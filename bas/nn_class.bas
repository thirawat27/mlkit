'===============================================================================
' QBNex Standard Library - nn_class ('$IMPORT:'nn_class')
'===============================================================================
' The classes Model and Optimizer: the calls of the module nn without NN_ and without
' handles. The class Tensor comes with them.
'
'   DIM net AS NEW Model, opt AS Optimizer, x AS Tensor, y AS Tensor
'   net.Linear(2, 16).ReLU.Linear(16, 3)
'   opt = net.Optimizer("adam", 0.01)
'   PRINT "loss"; net.Fit(opt, x, y, "cross_entropy", 50)
'   net.Classify(x).Print
'
' or a step at a time:
'
'   mark = Tensor.Mark
'   opt.ZeroGrad
'   loss = net.Forward(x).Loss(y, "mse")
'   loss.Backward
'   opt.Step
'   Tensor.Release mark
'
' Make a model with NEW Model. Release keeps the weights of a model; net.Free and opt.Free
' give their memory back. Raw is the handle inside. NN_Accuracy# and NN_OptimizerFor& take
' handles: NN_Accuracy(net.Predict(x).Raw, y.Raw).
' Classes need a QBNex newer than 3.1.0. Native: not in the web build.
'===============================================================================

'$IMPORT:'nn'
'$IMPORT:'tensor_class'

CLASS Optimizer
    Raw AS LONG

    METHOD Step ()
        NN_Step ME.Raw
    END METHOD

    METHOD ZeroGrad ()
        NN_ZeroGrad ME.Raw
    END METHOD

    METHOD SetLR (lr AS DOUBLE)
        NN_SetLR ME.Raw, lr
    END METHOD

    METHOD LR () AS DOUBLE
        LR = NN_LR#(ME.Raw)
    END METHOD

    METHOD ClipGrad (limit AS DOUBLE) AS DOUBLE
        ClipGrad = NN_ClipGrad#(ME.Raw, limit)
    END METHOD

    METHOD Free ()
        NN_FreeOptimizer ME.Raw
        ME.Raw = 0
    END METHOD
END CLASS

CLASS Model
    Raw AS LONG

    CONSTRUCTOR ()
        ME.Raw = NN_Model&
    END CONSTRUCTOR

    ' ---- layers, in the order the numbers go through them; each gives the model again
    METHOD Layer (spec AS STRING) AS Model
        NN_Layer ME.Raw, spec
        Layer = ME
    END METHOD

    METHOD Linear (inputs AS LONG, outputs AS LONG, OPTIONAL bias AS LONG = -1) AS Model
        NN_Linear ME.Raw, inputs, outputs, bias
        Linear = ME
    END METHOD

    METHOD Conv2d (inChannels AS LONG, outChannels AS LONG, kernel AS LONG, OPTIONAL stride AS LONG = 1, OPTIONAL padding AS LONG = 0) AS Model
        NN_Conv2d ME.Raw, inChannels, outChannels, kernel, stride, padding
        Conv2d = ME
    END METHOD

    METHOD MaxPool (OPTIONAL size AS LONG = 2) AS Model
        NN_MaxPool ME.Raw, size
        MaxPool = ME
    END METHOD

    METHOD AvgPool (OPTIONAL size AS LONG = 2) AS Model
        NN_AvgPool ME.Raw, size
        AvgPool = ME
    END METHOD

    METHOD GlobalAvgPool () AS Model
        NN_GlobalAvgPool ME.Raw
        GlobalAvgPool = ME
    END METHOD

    METHOD Flatten () AS Model
        NN_Flatten ME.Raw
        Flatten = ME
    END METHOD

    METHOD Dropout (fraction AS DOUBLE) AS Model
        NN_Dropout ME.Raw, fraction
        Dropout = ME
    END METHOD

    METHOD BatchNorm (features AS LONG) AS Model
        NN_BatchNorm ME.Raw, features
        BatchNorm = ME
    END METHOD

    METHOD LayerNorm (features AS LONG) AS Model
        NN_LayerNorm ME.Raw, features
        LayerNorm = ME
    END METHOD

    METHOD Embedding (count AS LONG, dimensions AS LONG) AS Model
        NN_Embedding ME.Raw, count, dimensions
        Embedding = ME
    END METHOD

    METHOD RNN (inputSize AS LONG, hiddenSize AS LONG, OPTIONAL layers AS LONG = 1, OPTIONAL nonlinearity AS STRING = "tanh", OPTIONAL bidirectional AS LONG = 0, OPTIONAL dropRate AS DOUBLE = 0, OPTIONAL lastOnly AS LONG = 0) AS Model
        NN_RNN ME.Raw, inputSize, hiddenSize, layers, nonlinearity, bidirectional, dropRate, lastOnly
        RNN = ME
    END METHOD

    METHOD LSTM (inputSize AS LONG, hiddenSize AS LONG, OPTIONAL layers AS LONG = 1, OPTIONAL bidirectional AS LONG = 0, OPTIONAL dropRate AS DOUBLE = 0, OPTIONAL lastOnly AS LONG = 0) AS Model
        NN_LSTM ME.Raw, inputSize, hiddenSize, layers, bidirectional, dropRate, lastOnly
        LSTM = ME
    END METHOD

    METHOD GRU (inputSize AS LONG, hiddenSize AS LONG, OPTIONAL layers AS LONG = 1, OPTIONAL bidirectional AS LONG = 0, OPTIONAL dropRate AS DOUBLE = 0, OPTIONAL lastOnly AS LONG = 0) AS Model
        NN_GRU ME.Raw, inputSize, hiddenSize, layers, bidirectional, dropRate, lastOnly
        GRU = ME
    END METHOD

    METHOD LastStep () AS Model
        NN_LastStep ME.Raw
        LastStep = ME
    END METHOD

    METHOD ReLU () AS Model
        NN_ReLU ME.Raw
        ReLU = ME
    END METHOD

    METHOD LeakyReLU (OPTIONAL slope AS DOUBLE = 0.01) AS Model
        NN_LeakyReLU ME.Raw, slope
        LeakyReLU = ME
    END METHOD

    METHOD ELU () AS Model
        NN_ELU ME.Raw
        ELU = ME
    END METHOD

    METHOD GELU () AS Model
        NN_GELU ME.Raw
        GELU = ME
    END METHOD

    METHOD SiLU () AS Model
        NN_SiLU ME.Raw
        SiLU = ME
    END METHOD

    METHOD Sigmoid () AS Model
        NN_Sigmoid ME.Raw
        Sigmoid = ME
    END METHOD

    METHOD Tanh () AS Model
        NN_Tanh ME.Raw
        Tanh = ME
    END METHOD

    METHOD Softmax () AS Model
        NN_Softmax ME.Raw
        Softmax = ME
    END METHOD

    ' ---- training
    METHOD Optimizer (kind AS STRING, OPTIONAL lr AS DOUBLE = 0.001, OPTIONAL decay AS DOUBLE = 0) AS Optimizer
        Optimizer = MLx_Optimizer(NN_Optimizer&(ME.Raw, kind, lr, decay))
    END METHOD

    METHOD Fit (opt AS Optimizer, x AS Tensor, y AS Tensor, loss AS STRING, epochs AS LONG, OPTIONAL batch AS LONG = 32, OPTIONAL verbose AS LONG = -1) AS DOUBLE
        Fit = NN_Fit#(ME.Raw, opt.Raw, x.Raw, y.Raw, loss, epochs, batch, verbose)
    END METHOD

    METHOD TrainEpoch (opt AS Optimizer, x AS Tensor, y AS Tensor, loss AS STRING, OPTIONAL batch AS LONG = 32, OPTIONAL shuffle AS LONG = -1) AS DOUBLE
        TrainEpoch = NN_TrainEpoch#(ME.Raw, opt.Raw, x.Raw, y.Raw, loss, batch, shuffle)
    END METHOD

    METHOD Train (flag AS LONG) AS Model
        NN_Train ME.Raw, flag
        Train = ME
    END METHOD

    ' ---- answers
    METHOD Forward (x AS Tensor) AS Tensor
        Forward = MLx_Tensor(NN_Forward&(ME.Raw, x.Raw))
    END METHOD

    METHOD Predict (x AS Tensor, OPTIONAL batch AS LONG = 256) AS Tensor
        Predict = MLx_Tensor(NN_Predict&(ME.Raw, x.Raw, batch))
    END METHOD

    METHOD Classify (x AS Tensor) AS Tensor
        Classify = MLx_Tensor(NN_Classify&(ME.Raw, x.Raw))
    END METHOD

    METHOD Evaluate (x AS Tensor, y AS Tensor) AS DOUBLE
        Evaluate = NN_Evaluate#(ME.Raw, x.Raw, y.Raw)
    END METHOD

    ' ---- looking at it, files and devices
    METHOD Summary () AS STRING
        Summary = NN_Summary$(ME.Raw)
    END METHOD

    METHOD ParamCount () AS _INTEGER64
        ParamCount = NN_ParamCount&&(ME.Raw)
    END METHOD

    METHOD Weight (weightName AS STRING) AS Tensor
        Weight = MLx_Tensor(NN_Weight&(ME.Raw, weightName))
    END METHOD

    METHOD Save (fileName AS STRING)
        NN_Save ME.Raw, fileName
    END METHOD

    METHOD Load (fileName AS STRING) AS Model
        NN_Load ME.Raw, fileName
        Load = ME
    END METHOD

    METHOD To (dev AS STRING) AS Model
        NN_To ME.Raw, dev
        To = ME
    END METHOD

    METHOD DeviceOf () AS STRING
        DeviceOf = NN_DeviceOf$(ME.Raw)
    END METHOD

    METHOD Free ()
        NN_Free ME.Raw
        ME.Raw = 0
    END METHOD
END CLASS

FUNCTION MLx_Optimizer (handle AS LONG) AS Optimizer
    DIM made AS Optimizer
    made.Raw = handle
    MLx_Optimizer = made
END FUNCTION
