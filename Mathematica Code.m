(* ::Package:: *)

(* ::Input:: *)
(*(*Setting the Directory and importing the required data.*)*)
(**)
(*SetDirectory["/Users/rubenrazzetti/Documents/University/Year 2/MPS217/Mathematica Project/Figures"]*)


(* ::Input:: *)
(*(*Importing the methonal data, which is centred on the carbon molecule*)*)
(**)
(*rawCarbon = Import["/Users/rubenrazzetti/Documents/University/Year 2/MPS217/Mathematica Project/system_coordinates_C.csv"]*)


(* ::Input:: *)
(*(*Importing the box dimensions for each frame, to use for cleaning the data of the PCBs*)*)
(**)
(*rawBoxDim = Import["/Users/rubenrazzetti/Documents/University/Year 2/MPS217/Mathematica Project/box_dimensions_C.csv"]*)


(* ::Input:: *)
(*(*Splicing the data to get the desired lists*)*)
(**)
(*header = First[rawCarbon]*)
(*rawCarbon = Rest[rawCarbon]*)


(* ::Input:: *)
(*(*Creating a list of just {Frame, AtomID, x, y, z}*)*)
(*rawPositions = rawCarbon[[All, {1,2,5,6,7}]]*)


(* ::Input:: *)
(*(*Sorting this list so that gathers the postions for each particle for every frame*)*)
(*rawTrajectories = GatherBy[rawPositions, #[[2]] &]*)


(* ::Input:: *)
(*(*Checking the dimensions of this list. Should be 1224 Particles, 2095 Frames, 5 Arguments*)*)
(*Dimensions[rawTrajectories]*)


(* ::Input:: *)
(*(*Plotting the x-path for a singular particle*)*)
(*rawPathPlot = ListLinePlot[rawTrajectories[[1]][[All, {1,3}]],*)
(*Frame -> True,*)
(*FrameLabel -> {"Frame Number [1 frame = 10ps]", "x Displacement [\[Angstrom]]"}*)
(*]*)


(* ::Input:: *)
(*(*The paricle teloports around at the edges of the box, caused by the PBCs so the data needs to be filtered*)*)


(* ::Input:: *)
(*(*Splicing the box dimensions*)*)
(**)
(*first2 = Header[rawBoxDim]*)
(*BoxDimAng = Rest[rawBoxDim]*)


(* ::Input:: *)
(*BoxDim = BoxDimAng[[All, {2,3,4}]] (* Creates a list of box dimensions for each frame {x, y, z}*)*)


(* ::Input:: *)
(*(*Cleaning the data*)*)
(**)
(*(*Creating and empty list to save the data to*)*)
(*cleanedTrajectories = ConstantArray[0, Length[rawTrajectories]];*)
(**)
(*(*Creating loops to go through the data and find where the jump between frames is larger than the box demsions for that frame and correcting the difference (Unwrapping the data). This is a very inefficient way, a faster way would be to use *)
(*a function, but I kept getting a length issue so had use a loop. I think the issue stems from there being 2094 differences*)
(*and 2095 instances of the same particles. So a basic n + 1 error, so I just used a For loop.*)*)
(**)
(*For[i=1,i<=Length[rawTrajectories],i++,*)
(*currentTraj=rawTrajectories[[i]];*)
(*coords=currentTraj[[All,3;;5]];*)
(*newCoords={First[coords]};*)
(**)
(*For[j=1,j<=Length[coords]-1,j++,*)
(*delta=coords[[j+1]]-coords[[j]];*)
(*box= BoxDim[[j]];*)
(*fixedDelta=delta-box*Round[delta/box];*)
(*newPoint=Last[newCoords]+fixedDelta;*)
(*AppendTo[newCoords,newPoint];];*)
(*cleanedTrajectories[[i]]=newCoords;];*)


(* ::Input:: *)
(*cleanedTrajectories*)


(* ::Input:: *)
(*(*Check dimensions to see if the code worked: should be left with just the position statements for each particle in every frame *)
(*{x, y, z}*)*)
(*Dimensions[cleanedTrajectories]*)


(* ::Input:: *)
(*(*Plooting the Path for 5 random Particles*)*)
(*cleanedPathPlot = ListLinePlot[{cleanedTrajectories[[1, All, 1]],*)
(*cleanedTrajectories[[2, All, 1]],*)
(*cleanedTrajectories[[76, All, 1]],*)
(*cleanedTrajectories[[579, All, 1]],*)
(*cleanedTrajectories[[812, All, 1]]},*)
(*PlotLegends->Placed[{"Particle 1","Particle 2","Particle 76","Particle 579","Particle 812"}, {Left, Bottom}],*)
(*Frame -> True,*)
(*FrameLabel -> {"Frame Number [1 frame = 10ps]", "x Displacement [\[Angstrom]]"}]*)


(* ::Input:: *)
(*(*Now need to calculate the MSD. Write a function that calculates the SD for each particle in each frame and map this to the*)
(*cleaned data. Then calculate the mean of this*)*)
(**)
(*(*Function:*)*)
(*CalculateSD = Function[trajectory,*)
(*Module[{start},*)
(**)
(*start = First[trajectory];*)
(*(trajectory[[All, 1]]-start[[1]])^2+(trajectory[[All, 2]]-start[[2]])^2+(trajectory[[All, 3]]-start[[3]])^2*)
(*]];*)


(* ::Input:: *)
(*(*For a few frames of all particles:*)*)
(*fewSquaredDiff = Map[CalculateSD, cleanedTrajectories[[All,1;;100]]];*)
(*fewMSD = Mean[fewSquaredDiff];*)
(*fewTimes=Range[0,Length[fewMSD]-1]*10;*)
(*fewMSD = Transpose[{fewTimes, fewMSD}];*)


(* ::Input:: *)
(*fewMSDPLOt = ListPlot[fewMSD,*)
(*PlotStyle->{Gray},*)
(*Frame -> True,*)
(*FrameLabel -> {"Time [ps]","MSD [\!\(\*SuperscriptBox[\(\[Angstrom]\), \(2\)]\)]"},*)
(*PlotLegends-> Placed[{"Unwrapped Simulation Data"}, {Left, Top}]]*)


(* ::Input:: *)
(*(*For all frames and all particles:*)*)
(*squaredDiff = Map[CalculateSD, cleanedTrajectories];*)
(*MSD = Mean[squaredDiff];*)
(*times=Range[0,Length[MSD]-1]*10;*)
(*MSD = Transpose[{times, MSD}];*)
(*MSDPlot = ListPlot[MSD,*)
(*Frame -> True,*)
(*FrameLabel -> {"Time [ps]","MSD [\!\(\*SuperscriptBox[\(\[Angstrom]\), \(2\)]\)]"},*)
(*BaseStyle->{FontSize->11,FontFamily->"Arial"},*)
(*PlotLegends-> Placed[{"Unwrapped Simulation Data"}, {Left, Top}],*)
(*PlotStyle->Gray]*)


(* ::Input:: *)
(**)


(* ::Input:: *)
(*fit = LinearModelFit[MSD, t, t]*)


(* ::Input:: *)
(*fitPlot = Plot[fit[t], {t,0, Max[times]},*)
(*PlotStyle -> {Red},*)
(*PlotLegends-> Placed[{"Linear Fit"},{Left, Top}]];*)
(**)


(* ::Input:: *)
(*fitted = Show[MSDPlot, fitPlot]*)


(* ::Input:: *)
(*(*Calculating the Diffusion Constant and its error using Einsteins Relation average((r(t)-r(0)^2))=6Dt, slope is D/t*)*)


(* ::Input:: *)
(*slope = fit["BestFitParameters"][[2]];*)
(*DCalc = slope/6;*)
(*DStandard = DCalc*10.0*)


(* ::Input:: *)
(*slopeError = fit["ParameterErrors"][[2]];*)
(*Error = slopeError/6;*)
(*ErrorStandard = Error*10.0*)


(* ::Input:: *)
(*(*Exporting Figures*)*)
(*Export["Unfiltered_Path_Figure.pdf", rawPathPlot]*)
(*Export["Filtered_Path_Figure.pdf", cleanedPathPlot]*)
(*Export["Few_MSD_Figure.pdf", fewMSDPLOt]*)
(*Export["MSD_Figure.pdf", MSDPlot]*)
(*Export["Fitted_MSD_Figure.pdf", fitted]*)


(* ::Input:: *)
(**)
