// Striped candy canes

// - Clean up total mess in main
// - Grid, rotary, heart, and other layouts
// - Test with fabric
// - Reverse angle for right-side cane?
// - Check in
//

/* [Base] */

// Add Base
_AddBase = true;

// Base Width
_BaseWidth = 150.0;

// Base Depth
_BaseDepth = 150.0;

// Base Height
_BaseHeight = 0.2;

/* [Stripes] */

// Rotation
_StripeRotation = 45.0;

// Height
_StripeHeight = 1.0;

// Stripe 1 Width
_Stripe1Width = 5.0;

// Stripe 2 Width
_Stripe2Width = 5.0;

// Stripe 3 Width
_Stripe3Width = 5.0;

// Gap between Stripes
_StripeGap = 0.4;

/* [Candy Cane] */

// Leg Length
_CandyCaneLegLength = 100.0;

// Leg Width
_CandyCaneLegWidth = 15;

// Hook Diameter
_CandyCaneHookDiameter = 50.0;

// Height
_CandyCaneHeight = 1.0;

/* [Extruders] */

// Base Extruder
_BaseExtruder = 1;

// Candy Cane Extruder
_CandyCaneExtruder = 1;

// Stripe 1 Extruder
_Stripe1Extruder = 2;

// Stripe 2 Extruder
_Stripe2Extruder = 3;

// Stripe 3 Extruder
_Stripe3Extruder = 4;

// [Extruder to render]
_WhichExtruder = "All"; // ["All", 1, 2, 3, 4, 5]

// Map a value of _WhichExtruder to an OpenSCAD color
function ExtruderColor(Extruder) = 
  (Extruder == 1  ) ? "red"    : 
  (Extruder == 2  ) ? "green"  : 
  (Extruder == 3  ) ? "blue"   : 
  (Extruder == 4  ) ? "pink"   :
  (Extruder == 5  ) ? "yellow" :
                      "purple" ;

/* End of customization */
module __Customizer_Limit__ () {}


// Candy Cane Math
function CandyCaneLength(LegLength, LegWidth, HookDiameter) = LegLength + LegWidth + HookDiameter / 2;

function CandyCaneWidth(HookDiameter) = HookDiameter;

// If _WhichExtruder is "All" or is not "All" and matches the 
// requested extruder, render the child nodes.

module Extruder(DoExtruder)
{
   color(ExtruderColor(DoExtruder))
   {
     if (_WhichExtruder == "All" || DoExtruder == _WhichExtruder)
     {
       children();
     }
   }
}

//
// RenderBase - Render the base.
//

module RenderBase(BaseWidth, BaseDepth, BaseHeight, BaseExtruder)
{
	Extruder(BaseExtruder)
	{
		linear_extrude(BaseHeight)
		{
			square([BaseWidth, BaseDepth], center=false);
		}
	}
}

//
// RenderStripes - Render a set of stripes that will be used to color the 
// candy canes.
//

module RenderStripes(BaseWidth, BaseDepth, Height, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder)
{
	//
	// Enlarge area to be striped so that the generated set of stripes 
	// fills the entire base at any desired rotation. This need not be 
	// exact since it it ultimately clipped into the final shape.
	//
	
	MaxBaseWidthDepth = max(BaseWidth, BaseDepth);
	
	DoubleBaseWidth = MaxBaseWidthDepth * 2;
	DoubleBaseDepth = MaxBaseWidthDepth * 2;
	
	intersection()
	{
		// Stripes
		translate([MaxBaseWidthDepth / 2, MaxBaseWidthDepth / 2, 0])
		{
			rotate([0, 0, StripeRotation])
			{
				translate([-MaxBaseWidthDepth, -MaxBaseWidthDepth, 0])
				{
					StripeGroupWidth = Stripe1Width + Stripe2Width + Stripe3Width + (3 * StripeGap);
					StripeGroupCount = DoubleBaseWidth / StripeGroupWidth;
					
					for (StripeGroup = [0 : StripeGroupCount])
					{
						translate([StripeGroup * StripeGroupWidth, 0, 0])
						{
							Extruder(Stripe1Extruder)
							{
								linear_extrude(Height)
								{
									square([Stripe1Width, DoubleBaseDepth], center=false);
								}
							}
							
							Extruder(Stripe2Extruder)
							{
								translate([StripeGap + Stripe1Width, 0, 0])
								{
									linear_extrude(Height)
									{
										square([Stripe2Width, DoubleBaseDepth], center=false);
									}
								}
							}
					
							Extruder(Stripe3Extruder)
							{
								translate([(2 * StripeGap) + Stripe1Width + Stripe2Width, 0, 0])
								{
									linear_extrude(Height)
									{
										square([Stripe3Width, DoubleBaseDepth], center=false);
									}
								}
							}
						}
					}
				}
			}
		}
		
		// Base-shaped clipping rectangle
		cube([BaseWidth, BaseDepth, 2 * Height], center=false);
	}
}

//
// RenderCandyCane2D_Left - Render candy cane with leg on the left.
//

module RenderCandyCane2D_Left(LegLength, LegWidth, HookDiameter)
{
	translate([0, LegWidth / 2, 0])
	{
		union()
		{
			// Leg
			square([LegWidth, LegLength], center=false);
			
			// Hook
			translate([HookDiameter / 2, LegLength, 0])
			{
				intersection()
				{
					difference()
					{
						circle(d=HookDiameter, $fn=99);
						circle(d=HookDiameter - 2 * LegWidth, $fn=99);
					}
					
					translate([-HookDiameter / 2, 0, 0])
					{
						square([HookDiameter, HookDiameter / 2], center=false);
					}
				}
			}
			
			// Hook Tip
			translate([HookDiameter - LegWidth / 2, LegLength, 0])
			{
				circle(d=LegWidth, $fn=99);
			}
			
			// 	Leg Tip
			translate([LegWidth / 2, 0, 0])
			{
				circle(d=LegWidth, $fn=99);
			}
		}
	}
}

//
// RenderCandyCane2D_Right - Render candy cane with leg on the right.
//

module RenderCandyCane2D_Right(LegLength, LegWidth, HookDiameter)
{
	translate([0, LegWidth / 2, 0])
	{
		union()
		{
			// Leg
			translate([HookDiameter - LegWidth, 0, 0])
			{
				square([LegWidth, LegLength], center=false);
			}
			
			// Hook
			translate([HookDiameter / 2, LegLength, 0])
			{
				intersection()
				{
					difference()
					{
						circle(d=HookDiameter, $fn=99);
						circle(d=HookDiameter - 2 * LegWidth, $fn=99);
					}
					
					translate([-HookDiameter / 2, 0, 0])
					{
						square([HookDiameter, HookDiameter / 2], center=false);
					}
				}
			}
			
			// Hook Tip
			translate([LegWidth / 2, LegLength, 0])
			{
				circle(d=LegWidth, $fn=99);
			}
			
			// 	Leg Tip
			translate([HookDiameter - LegWidth / 2, 0, 0])
			{
				circle(d=LegWidth, $fn=99);
			}
		}
	}
}

module RenderCandyCane2D(LeftRight, LegLength, LegWidth, HookDiameter)
{
	if (LeftRight)
	{
		RenderCandyCane2D_Left(LegLength, LegWidth, HookDiameter);
	}
	else
	{
		RenderCandyCane2D_Right(LegLength, LegWidth, HookDiameter);
	}
}

module RenderCandyCane3D(LeftRight, CandyCaneLegLength, CandyCaneLegWidth, CandyCaneHookDiameter, CandyCaneHeight, StripeHeight, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, CandyCaneExtruder, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder)
{
	// EXPLAIN THIS
	intersection()
	{
		// Candy cane shape
		linear_extrude(CandyCaneHeight + StripeHeight)
		{
			RenderCandyCane2D(LeftRight, CandyCaneLegLength, CandyCaneLegWidth, CandyCaneHookDiameter);
		}

		union()
		{
			// Actual candy cane
			Extruder(CandyCaneExtruder)
			{
				linear_extrude(CandyCaneHeight)
				{
					RenderCandyCane2D(LeftRight, CandyCaneLegLength, CandyCaneLegWidth, CandyCaneHookDiameter);
				}
			}
			
			// Stripes
			translate([0, 0, CandyCaneHeight])
			{
				RenderStripes(CandyCaneWidth(CandyCaneHookDiameter), CandyCaneLength(CandyCaneLegLength, CandyCaneLegWidth, CandyCaneHookDiameter), StripeHeight - .0001, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder);
			}
		}
	}
}
		
module main(Args)
{
	// Base
	if (Args.Base.AddBase)
	{
		RenderBase(Args.Base.BaseWidth, Args.Base.BaseDepth, Args.Base.BaseHeight, Args.Base.BaseExtruder);
	}
	
	// Striped Candy Canes
	CandyCaneElevation = Args.Base.AddBase ? Args.Base.BaseHeight : 0;
	
	// Rise above the base (if any)
	translate([0, 0, CandyCaneElevation])
	{
		// BEGIN TEMPORARY TEST CODE
		StripeRotation        = Args.Stripe.StripeRotation;
		StripeHeight          = Args.Stripe.StripeHeight;
		Stripe1Width          = Args.Stripe.Stripe1Width;
		Stripe2Width          = Args.Stripe.Stripe2Width;
		Stripe3Width          = Args.Stripe.Stripe3Width;
		StripeGap			  = Args.Stripe.StripeGap;
		Stripe1Extruder       = Args.Stripe.Stripe1Extruder;
		Stripe2Extruder       = Args.Stripe.Stripe2Extruder;
		Stripe3Extruder       = Args.Stripe.Stripe3Extruder;
		CandyCaneLegLength    = Args.CandyCane.CandyCaneLegLength;
		CandyCaneLegWidth     = Args.CandyCane.CandyCaneLegWidth;			
		CandyCaneHeight       = Args.CandyCane.CandyCaneHeight;	
		CandyCaneHookDiameter = Args.CandyCane.CandyCaneHookDiameter;	
		CandyCaneExtruder     = Args.CandyCane.CandyCaneExtruder;

		translate([1, 2, 0])
		{
			RenderCandyCane3D(false, CandyCaneLegLength, CandyCaneLegWidth, CandyCaneHookDiameter, CandyCaneHeight, StripeHeight, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, CandyCaneExtruder, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder);
		}

		translate([2, 2, 0])
		{
			RenderCandyCane3D(true, CandyCaneLegLength / 2, CandyCaneLegWidth /2 , CandyCaneHookDiameter / 2, CandyCaneHeight, StripeHeight, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, CandyCaneExtruder, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder);
		}

		translate([CandyCaneLegWidth / 2 + 5, 2, 0])
		{
			RenderCandyCane3D(true, CandyCaneLegLength / 4, CandyCaneLegWidth /4 , CandyCaneHookDiameter / 4, CandyCaneHeight, StripeHeight, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, CandyCaneExtruder, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder);
		}
		
		
		translate([2 + CandyCaneWidth(CandyCaneHookDiameter), 2, 0])
		{
			RenderCandyCane3D(true, CandyCaneLegLength, CandyCaneLegWidth, CandyCaneHookDiameter, CandyCaneHeight, StripeHeight, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, CandyCaneExtruder, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder);
		}

		translate([3 * Args.Base.BaseWidth / 4, Args.Base.BaseDepth / 2, 0])
		{
			for (Rot = [0 : 30 : 360])
			{
				rotate([0, 0, Rot])
				{
					translate([0, 7, 0])
					{
						RenderCandyCane3D(true, CandyCaneLegLength / 4, CandyCaneLegWidth /4 , CandyCaneHookDiameter / 4, CandyCaneHeight, StripeHeight, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, CandyCaneExtruder, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder);
					}
				}
			}
		}

		translate([3 * Args.Base.BaseWidth / 6, 25, 0])
		{
			rotate([0, 0, -90])
			{
				RenderCandyCane3D(true, CandyCaneLegLength / 2, CandyCaneLegWidth /2 , CandyCaneHookDiameter / 2, CandyCaneHeight, StripeHeight, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, CandyCaneExtruder, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder);
			}
		}
		// END TEMPORARY TEST CODE
	}
}

// Gather all of the arguments
_BaseArgs = 
	object(
			[
				["AddBase",				_AddBase],
				["BaseWidth",			_BaseWidth],		
				["BaseDepth",			_BaseDepth],		
				["BaseHeight",			_BaseHeight],
				["BaseExtruder",		_BaseExtruder]
			]
		  );

_StripeArgs = 
	object(
			[
				["StripeRotation",		_StripeRotation],
				["StripeHeight",		_StripeHeight],
				["Stripe1Width",		_Stripe1Width],		
				["Stripe2Width",		_Stripe2Width],		
				["Stripe3Width",		_Stripe3Width],
				["StripeGap",			_StripeGap],
				["Stripe1Extruder",		_Stripe1Extruder],
				["Stripe2Extruder",		_Stripe2Extruder],
				["Stripe3Extruder",		_Stripe3Extruder]
			]
          );
			
_CandyCaneArgs = 
	object(
			[
				["CandyCaneHeight",			_CandyCaneHeight],
				["CandyCaneLegLength",		_CandyCaneLegLength],	
				["CandyCaneLegWidth",		_CandyCaneLegWidth],
				["CandyCaneHookDiameter",	_CandyCaneHookDiameter],
				["CandyCaneExtruder",		_CandyCaneExtruder]
			]
	      );
		 
_Args = 
	object(
			[
				["Base",		_BaseArgs],
				["Stripe",		_StripeArgs],
				["CandyCane",	_CandyCaneArgs]
			]
		  );
			
main(_Args);

