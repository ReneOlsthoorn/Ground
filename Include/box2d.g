

#define B2_MAX_POLYGON_VERTICES 8
#define B2_PI 3.14159265359f

#define b2BodyType_b2_staticBody 0
#define b2BodyType_b2_kinematicBody 1
#define b2BodyType_b2_dynamicBody 2
#define b2BodyType_b2_bodyTypeCount 3


class b2WorldId struct
{
	u16 index1;
	u16 generation;
}

class b2BodyId struct
{
	i32 index1;
	u16 world0;
	u16 generation;
}

class b2ShapeId struct
{
	i32 index1;
	u16 world0;
	u16 generation;
}

class b2Vec2 struct
{
	f32 x;
	f32 y;
}

class b2Rot struct
{
	f32 c;    // cosine
	f32 s;    // sine
}

class b2CosSin struct
{
	f32 cosine;
	f32 sine;
}

class b2MotionLocks struct
{
	/// Prevent translation along the x-axis
	bool linearX;

	/// Prevent translation along the y-axis
	bool linearY;

	/// Prevent rotation around the z-axis
	bool angularZ;
}


class b2Circle struct
{
	/// The local center
	b2Vec2 center;

	/// The radius
	f32 radius;
}


/// A solid capsule can be viewed as two semicircles connected by a rectangle.
class b2Capsule struct
{
	/// Local center of the first semicircle
	b2Vec2 center1;

	/// Local center of the second semicircle
	b2Vec2 center2;

	/// The radius of the semicircles
	f32 radius;
}


class b2Polygon
{
	/// The polygon vertices
	b2Vec2[B2_MAX_POLYGON_VERTICES] vertices;

	/// The outward normal vectors of the polygon sides
	b2Vec2[B2_MAX_POLYGON_VERTICES] normals;

	/// The centroid of the polygon
	b2Vec2 centroid;

	/// The external radius for rounded polygons
	f32 radius;

	/// The number of polygon vertices
	i32 count;
}


class b2Capacity
{
	/// Number of expected static shapes.
	i32 staticShapeCount;

	/// Number of expected dynamic and kinematic shapes.
	i32 dynamicShapeCount;

	/// Number of expected static bodies.
	i32 staticBodyCount;

	/// Number of expected dynamic and kinematic bodies.
	i32 dynamicBodyCount;

	/// Number of expected contacts.
	i32 contactCount;

	/// Reserve arena allocator space, used for temporary allocations.
	i32 arenaByteCount;
}


class b2WorldDef
{
	/// Gravity vector. Box2D has no up-vector defined.
	b2Vec2 gravity;

	/// Restitution speed threshold, usually in m/s. Collisions above this speed have restitution
	/// applied (will bounce).
	f32 restitutionThreshold;

	/// Number of iterations of the restitution solver. More iterations can lead to less box
	/// spinning.
	/// @see B2_MAX_RESTITUTION_ITERATIONS
	i32 restitutionIterations;

	/// Enable full contact propagation in the restitution solver. Expensive. (Experimental)
	bool enableRestitutionPropagation;

	/// Threshold speed for hit events. Usually meters per second.
	f32 hitEventThreshold;

	/// Contact stiffness. Cycles per second. Increasing this increases the speed of overlap
	/// recovery, but can introduce jitter.
	f32 contactHertz;

	/// Contact bounciness. Non-dimensional. You can speed up overlap recovery by decreasing this
	/// with the trade-off that overlap resolution becomes more energetic.
	f32 contactDampingRatio;

	/// This parameter controls how fast overlap is resolved and usually has units of meters per
	/// second. This only puts a cap on the resolution speed. The resolution speed is increased by
	/// increasing the hertz and/or decreasing the damping ratio.
	f32 contactSpeed;

	/// Maximum linear speed. Usually meters per second.
	f32 maximumLinearSpeed;

	/// Optional mixing callback for friction. The default uses sqrt(frictionA * frictionB).
	ptr frictionCallback;

	/// Optional mixing callback for restitution. The default uses max(restitutionA, restitutionB).
	ptr restitutionCallback;

	/// Can bodies go to sleep to improve performance
	bool enableSleep;

	/// Enable continuous collision
	bool enableContinuous;

	/// Number of workers for multithreading. Box2D performs best when using performance cores and
	/// accessing a single L3 cache (uniform memory). Efficiency cores and SMT provide little
	/// benefit and may even harm performance. This is clamped to the range [1, B2_MAX_WORKERS]. If
	/// task callbacks are provided then Box2D will use the user provided task system. If no task
	/// callbacks are installed then Box2D will run single-threaded with a worker count of 1, or use
	/// the internal scheduler with a worker count greater than 1.
	i32 workerCount;

	/// Function to spawn tasks
	ptr enqueueTask;

	/// Function to finish a task
	ptr finishTask;

	/// User context that is provided to enqueueTask and finishTask
	ptr userTaskContext;

	/// User data
	ptr userData;

	/// Optional initial capacities
	b2Capacity capacity;

	/// Used internally to detect a valid definition. DO NOT SET.
	i32 internalValue;
	i32 _filler1;
}


class b2BodyDef
{
	/// The body type: static, kinematic, or dynamic.
	i32 type;

	/// The initial world position of the body. Bodies should be created with the desired position.
	/// @note Creating bodies at the origin and then moving them nearly doubles the cost of body
	/// creation, especially if the body is moved after shapes have been added.
	b2Vec2 position;

	/// The initial world rotation of the body. Use b2MakeRot() if you have an angle.
	b2Rot rotation;

	/// The initial linear velocity of the body's origin. Usually in meters per second.
	b2Vec2 linearVelocity;

	/// The initial angular velocity of the body. Radians per second.
	f32 angularVelocity;

	/// Linear damping is used to reduce the linear velocity. The damping parameter can be larger
	/// than 1 but the damping effect becomes sensitive to the time step when the damping parameter
	/// is large. Generally linear damping is undesirable because it makes objects move slowly as if
	/// they are floating.
	f32 linearDamping;

	/// Angular damping is used to reduce the angular velocity. The damping parameter can be larger
	/// than 1.0f but the damping effect becomes sensitive to the time step when the damping
	/// parameter is large. Angular damping can be used to slow down rotating bodies.
	f32 angularDamping;

	/// Scale the gravity applied to this body. Non-dimensional.
	f32 gravityScale;

	/// Sleep speed threshold, default is 0.05 meters per second
	f32 sleepThreshold;

	/// Continuous collision safety factor. The solver only uses continuous collision if there is a
	/// risk of tunneling. If the body is moving fast enough to risk tunneling then it is considered
	/// a "fast body". This improves performance and prevents movement hitches. If a body moving N
	/// meters risks tunneling, then the body will be considered fast if it moves more than a
	/// safetyFactor times N meters over one full time step. Non-dimensional. Recommended range
	/// [0.01, 0.5]. Default is 0.5 for high performance with low tunneling risk.
	f32 safetyFactor;

	/// Optional body name for debugging. Up to B2_NAME_LENGTH characters
	ptr name;

	/// Use this to store application specific body data.
	ptr userData;

	/// Motion locks to restrict linear and angular movement. Caution: may lead to softer
	/// constraints along the locked direction
	b2MotionLocks motionLocks;

	/// Set this flag to false if this body should never fall asleep.
	bool enableSleep;

	/// Is this body initially awake or sleeping?
	bool isAwake;

	/// Treat this dynamic body as a high speed object that performs continuous collision detection
	/// against dynamic and kinematic bodies, but not other bullet bodies.
	/// @warning Bullets should be used sparingly. They are not a solution for general
	/// dynamic-versus-dynamic continuous collision. They do not guarantee accurate collision if
	/// both bodies are fast moving because the bullet does a continuous check after all non-bullet
	/// bodies have moved. You could get unlucky and have the bullet body end a time step very close
	/// to a non-bullet body and the non-bullet body then moves over the bullet body. In continuous
	/// collision, initial overlap is ignored to avoid freezing bodies in place. I do not recommend
	/// using them for game projectiles if precise collision timing is needed. Instead consider
	/// using a ray or shape cast. You can use a marching ray or shape cast for a projectile that
	/// moves over time. If you want a fast moving projectile to collide with a fast moving target,
	/// you need to consider the relative movement in your ray or shape cast. This is out of the
	/// scope of Box2D. So what are good use cases for bullets? Pinball games or games with dynamic
	/// containers that hold other objects. It should be a use case where it doesn't break the game
	/// if there is a collision missed, but having them captured improves the quality of the game.
	bool isBullet;

	/// Used to disable a body. A disabled body does not move or collide.
	bool isEnabled;

	/// This allows this body to bypass rotational speed limits. Should only be used for circular
	/// objects, like wheels.
	bool allowFastRotation;

	/// Enable contact recycling. True by default. Leaving this enabled improves performance but may
	/// lead to ghost collisions that should be avoided on characters.
	bool enableContactRecycling;

	/// Used internally to detect a valid definition. DO NOT SET.
	i32 internalValue;
}



/// The surface material groups together parameters related to the shape surface, which is the 2D
/// boundary. Surface materials allow chain shapes to have per segment properties.
/// @ingroup shape
class b2SurfaceMaterial
{
	/// The Coulomb (dry) friction coefficient, usually in the range [0,1].
	f32 friction;

	/// The coefficient of restitution (bounce) usually in the range [0,1].
	/// https://en.wikipedia.org/wiki/Coefficient_of_restitution
	f32 restitution;

	/// The rolling resistance usually in the range [0,1].
	f32 rollingResistance;

	/// The tangent speed for conveyor belts
	f32 tangentSpeed;

	/// User material identifier. This is passed with query results and to friction and restitution
	/// combining functions. It is not used internally.
	u64 userMaterialId;

	/// Custom debug draw color.
	u32 customColor;
	u32 _filler1;
}


/// This is used to filter collision on shapes. It affects shape-vs-shape collision and
/// shape-versus-query collision (such as b2World_CastRay).
/// @ingroup shape
class b2Filter
{
	/// The collision category bits. Normally you would just set one bit. The category bits should
	/// represent your application object types. For example:
	/// @code{.cpp}
	/// enum MyCategories
	/// {
	///    Static  = 0x00000001,
	///    Dynamic = 0x00000002,
	///    Debris  = 0x00000004,
	///    Player  = 0x00000008,
	///    // etc
	/// };
	/// @endcode
	u64 categoryBits;

	/// The collision mask bits. This states the categories that this shape would accept for
	/// collision. For example, you may want your player to only collide with static objects and
	/// other players.
	/// @code{.c}
	/// maskBits = Static | Player;
	/// @endcode
	u64 maskBits;

	/// Collision groups allow a certain group of objects to never collide (negative) or always
	/// collide (positive). A group index of zero has no effect. Non-zero group filtering always
	/// wins against the mask bits. For example, you may want ragdolls to collide with other
	/// ragdolls but you don't want ragdoll self-collision. In this case you would give each ragdoll
	/// a unique negative group index and apply that group index to all shapes on the ragdoll.
	i32 groupIndex;
	i32 _filler1;
}


class b2ShapeDef
{
	/// Use this to store application specific shape data.
	ptr userData;

	/// The surface material for this shape.
	b2SurfaceMaterial material;

	/// The density, usually in kg/m^2. This is not part of the surface material because this is for
	/// the interior, which may have other considerations, such as being hollow. For example a wood
	/// barrel may be hollow or full of water.
	f32 density;
	f32 _filler1;

	/// Collision filtering data.
	b2Filter filter;

	/// Enable custom filtering. Only one of the two shapes needs to enable custom filtering. See
	/// b2World_SetCustomFilterCallback.
	bool enableCustomFiltering;

	/// A sensor shape generates overlap events but never generates a collision response. Fast
	/// moving sensors may miss overlaps. Instead, use a ray or shape cast for those scenarios.
	/// Sensors still contribute to the body mass if they have non-zero density.
	/// @note Sensor events are disabled by default.
	/// @see enableSensorEvents
	bool isSensor;

	/// Enable sensor events for this shape. This applies to sensors and non-sensors. Both shapes
	/// involved must have this flag set to true. False by default, even for sensors.
	bool enableSensorEvents;

	/// Enable contact events for this shape. Only applies to kinematic and dynamic bodies. Only one
	/// shape involved needs this flag set to true. Ignored for sensors. False by default.
	bool enableContactEvents;

	/// Enable hit events for this shape. Only applies to kinematic and dynamic bodies. Only one
	/// shape involved needs this flag set to true. Ignored for sensors. False by default.
	bool enableHitEvents;

	/// Enable pre-solve contact events for this shape. Only applies to dynamic bodies. These are
	/// expensive and must be carefully handled due to multithreading. Ignored for sensors.
	bool enablePreSolveEvents;

	/// When shapes are created they will scan the environment for collision the next time step.
	/// This can significantly slow down static body creation when there are many static shapes.
	/// This flag is ignored for dynamic and kinematic shapes which always invoke contact creation.
	bool invokeContactCreation;

	/// Should the body update the mass properties when this shape is created. Default is true.
	/// Warning: if this is false, you MUST call b2Body_UpdateMassFromShapes or b2Body_SetMassData
	/// before simulating the world.
	bool updateBodyMass;

	/// Used internally to detect a valid definition. DO NOT SET.
	i32 internalValue;
	i32 _filler2;
}

// Functions of the libraries that are not declared in box2d.g and raylib.g
class b2Segment {
	b2Vec2 point1;
	b2Vec2 point2;
}
class b2Hull {
	b2Vec2[B2_MAX_POLYGON_VERTICES] points;
	i32 count;
}

dll box2d function b2DefaultWorldDef() : b2WorldDef;
dll box2d function b2CreateWorld(ptr worldDef) : b2WorldId;
dll box2d function b2DestroyWorld(b2WorldId worldId);
dll box2d function b2DefaultBodyDef() : b2BodyDef;
dll box2d function b2CreateBody(b2WorldId worldId, ptr bodyDef) : b2BodyId;
dll box2d function b2ComputeCosSin(f32 radians) : b2CosSin;
dll box2d function b2MakeBox(f32 halfWidth, f32 halfHeight) : b2Polygon;
dll box2d function b2DefaultShapeDef() : b2ShapeDef;
dll box2d function b2CreatePolygonShape(b2BodyId bodyId, ptr shapeDef, ptr polygon) : b2ShapeId;
dll box2d function b2CreateCircleShape(b2BodyId bodyId, ptr shapeDef, ptr circle) : b2ShapeId;
dll box2d function b2CreateCapsuleShape(b2BodyId bodyId, ptr shapeDef, ptr capsule) : b2ShapeId;
dll box2d function b2World_Step(b2WorldId worldId, f32 timeStep, i32 subStepCount);
dll box2d function b2Body_GetPosition(b2BodyId bodyId) : b2Vec2;
dll box2d function b2Body_GetRotation(b2BodyId bodyId) : b2Rot;
dll box2d function b2Body_SetTransform(b2BodyId bodyId, b2Vec2 position, b2Rot rotation);
dll box2d function b2Body_SetLinearVelocity(b2BodyId bodyId, b2Vec2 linearVelocity);
dll box2d function b2Body_SetAngularVelocity(b2BodyId bodyId, f32 angularVelocity);
dll box2d function b2Body_ApplyLinearImpulseToCenter(b2BodyId bodyId, b2Vec2 impulse, bool wake);
dll box2d function b2Body_Enable(b2BodyId bodyId);
dll box2d function b2Body_Disable(b2BodyId bodyId);
dll box2d function b2Body_IsEnabled(b2BodyId bodyId) : bool;
dll box2d function b2Atan2(f32 y, f32 x) : f32;
dll box2d function b2CreateSegmentShape(b2BodyId bodyId, ptr shapeDef, ptr segment) : b2ShapeId;
dll box2d function b2ComputeHull(ptr points, i32 count) : b2Hull;
dll box2d function b2MakePolygon(ptr hull, f32 radius) : b2Polygon;
dll box2d function b2Body_GetLinearVelocity(b2BodyId bodyId) : b2Vec2;
