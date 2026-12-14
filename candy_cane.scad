// Striped candy canes

//
// - Tubular cane left/right are wrong
// - Tubular striped cane
// - Grid, rotary, heart, and other layouts
// - Test with fabric
// - Reverse stripe angle for right-side cane?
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

// Arm Length
_CandyCaneArmLength = 15.0;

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
		translate([MaxBaseWidthDepth / 2, MaxBaseWidthDepth / 2, 0.001])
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

module RenderCandyCane2D_Left(LegLength, ArmLength, LegWidth, HookDiameter)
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
			
			// Arm
			translate([HookDiameter - LegWidth, LegLength - ArmLength, 0])
			{
				square([LegWidth, ArmLength], center=false);
			}
			
			// Hook Tip
			translate([HookDiameter - LegWidth / 2, LegLength - ArmLength, 0])
			{
				circle(d=LegWidth, $fn=99);
			}
			
			// Leg Tip
			translate([LegWidth / 2, 0, 0])
			{
				circle(d=LegWidth, $fn=99);
			}
		}
	}
}

module RenderCandyCane2D_Right(LegLength, ArmLength, LegWidth, HookDiameter)
{
	translate([HookDiameter / 2, 0, LegWidth / 2])
	{
		rotate([0, -180, 0])
		{
			translate([-HookDiameter / 2, 0, -LegWidth / 2])
			{
				RenderCandyCane2D_Left(LegLength, ArmLength, LegWidth, HookDiameter);
			}
		}
	}
}

//
// RenderCandyCane2D_Right - Render candy cane with leg on the right.
//

module RenderCandyCane2D(LeftRight, LegLength, ArmLength, LegWidth, HookDiameter)
{
	if (LeftRight)
	{
		RenderCandyCane2D_Left(LegLength, ArmLength, LegWidth, HookDiameter);
	}
	else
	{
		RenderCandyCane2D_Right(LegLength, ArmLength, LegWidth, HookDiameter);
	}
}

module RenderCandyCaneTubular_Left(LegLength, ArmLength, LegWidth, HookDiameter)
{
	translate([0, LegWidth / 2, 0])
	{
		union()
		{
			// Leg
			translate([HookDiameter - LegWidth / 2, 0, LegWidth / 2])
			{
				rotate([-90, 0, 0])
				{
					cylinder(h=LegLength, d=LegWidth, center=false, $fn=99);
				}
			}
			
			// Hook
			translate([HookDiameter - LegWidth - LegWidth / 2, LegLength, -LegWidth / 2])
			{
				rotate_extrude(angle=180, $fn=99)
				{
					translate([LegWidth, LegWidth, 0])
					{
						circle(d=LegWidth, $fn=99);
					}
				}
			}
			
			// Arm
			translate([LegWidth / 2, LegLength - ArmLength, LegWidth / 2])
			{
				rotate([-90, 0, 0])
				{
					cylinder(h=ArmLength, d=LegWidth, center=false, $fn=99);
				}
			}
			
			// Hook Tip
			translate([LegWidth / 2, LegLength - ArmLength, LegWidth / 2])
			{
					sphere(d=LegWidth, $fn=99);
			}
			
			// Leg Tip
			translate([HookDiameter - LegWidth / 2, 0, LegWidth / 2])
			{
				sphere(d=LegWidth, $fn=99);
			}
		}
	}
}

module RenderCandyCaneTubular_Right(LegLength, ArmLength, LegWidth, HookDiameter)
{
	translate([HookDiameter / 2, 0, LegWidth / 2])
	{
		rotate([0, -180, 0])
		{
			translate([-HookDiameter / 2, 0, -LegWidth / 2])
			{
				RenderCandyCaneTubular_Left(LegLength, ArmLength, LegWidth, HookDiameter);
			}
		}
	}
}

module RenderCandyCaneTubular(LeftRight, LegLength, ArmLength, LegWidth, HookDiameter)
{
	if (LeftRight)
	{
		RenderCandyCaneTubular_Left(LegLength, ArmLength, LegWidth, HookDiameter);
	}
	else
	{
		RenderCandyCaneTubular_Right(LegLength, ArmLength, LegWidth, HookDiameter);
	}
}

//
// RenderCandyCane3D - Render a striped candy cane (leg on left or right) atop a candy-cane shaped base.
//

module RenderCandyCane3D(LeftRight, CandyCaneLegLength, CandyCaneArmLength, CandyCaneLegWidth, CandyCaneHookDiameter, CandyCaneHeight, StripeHeight, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, CandyCaneExtruder, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder)
{
	intersection()
	{
		union()
		{
			// Render candy cane base
			Extruder(CandyCaneExtruder)
			{
				linear_extrude(CandyCaneHeight)
				{
					RenderCandyCane2D(LeftRight, CandyCaneLegLength, CandyCaneArmLength, CandyCaneLegWidth, CandyCaneHookDiameter);
				}
			}
			
			// Stripes
			translate([0, 0, CandyCaneHeight])
			{
				RenderStripes(CandyCaneWidth(CandyCaneHookDiameter), CandyCaneLength(CandyCaneLegLength, CandyCaneLegWidth, CandyCaneHookDiameter), StripeHeight - .0001, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder);
			}
		}
		
		// Use candy cane shape to remove out-of-bounds stripes
		linear_extrude(CandyCaneHeight + StripeHeight)
		{
			RenderCandyCane2D(LeftRight, CandyCaneLegLength, CandyCaneArmLength, CandyCaneLegWidth, CandyCaneHookDiameter);
		}
	}
}
	
module main(Args)
{
	// Get the arguments
	AddBase				  = Args.Base.AddBase;
	BaseWidth             = Args.Base.BaseWidth;
	BaseDepth             = Args.Base.BaseDepth;
	BaseHeight            = Args.Base.BaseHeight;
	BaseExtruder          = Args.Base.BaseExtruder;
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
	CandyCaneArmLength    = Args.CandyCane.CandyCaneArmLength;
	CandyCaneLegWidth     = Args.CandyCane.CandyCaneLegWidth;			
	CandyCaneHeight       = Args.CandyCane.CandyCaneHeight;	
	CandyCaneHookDiameter = Args.CandyCane.CandyCaneHookDiameter;	
	CandyCaneExtruder     = Args.CandyCane.CandyCaneExtruder;
	
	// Base
	if (AddBase)
	{
		RenderBase(BaseWidth, BaseDepth, BaseHeight, BaseExtruder);
	}
	
	// Striped Candy Canes
	CandyCaneElevation = AddBase ? BaseHeight : 0;
	
	// Rise above the base (if any)
	translate([0, 0, CandyCaneElevation])
	{
		RenderCandyCane3D(true, CandyCaneLegLength, CandyCaneArmLength, CandyCaneLegWidth, CandyCaneHookDiameter, CandyCaneHeight, StripeHeight, StripeRotation, Stripe1Width, Stripe2Width, Stripe3Width, StripeGap, CandyCaneExtruder, Stripe1Extruder, Stripe2Extruder, Stripe3Extruder);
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
				["CandyCaneArmLength",		_CandyCaneArmLength],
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
//RenderCandyCaneTubular_Left(_CandyCaneLegLength, _CandyCaneArmLength, _CandyCaneLegWidth, _CandyCaneHookDiameter);
//RenderCandyCaneTubular_Right(_CandyCaneLegLength, _CandyCaneArmLength, _CandyCaneLegWidth, _CandyCaneHookDiameter);
